package com.ruoyi.device.tcp.manager;


import com.ruoyi.device.domain.Device;
import com.ruoyi.device.service.IDeviceCommunicationService;
import com.ruoyi.device.service.IDeviceService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;

import javax.annotation.PostConstruct;
import javax.annotation.PreDestroy;
import java.util.concurrent.*;

@Component
public class DeviceTimeoutTaskManager {

    private static final Logger log = LoggerFactory.getLogger(DeviceTimeoutTaskManager.class);

    // 定时任务线程池
    private ScheduledExecutorService scheduler;

    // 管理每个设备的定时器（deviceId -> 定时任务）
    private final ConcurrentHashMap<String, ScheduledFuture<?>> deviceTimeoutTasks = new ConcurrentHashMap<>();

    @Autowired
    private IDeviceService deviceService;

    @Autowired
    private StringRedisTemplate stringRedisTemplate;

    @Autowired
    private IDeviceCommunicationService deviceCommunicationService;

    @PostConstruct
    public void init() {
        scheduler = Executors.newScheduledThreadPool(4);
    }

    @PreDestroy
    public void destroy() {
        if (scheduler != null) {
            scheduler.shutdown();
        }
        // 取消所有定时任务
        for (ScheduledFuture<?> task : deviceTimeoutTasks.values()) {
            task.cancel(false);
        }
        deviceTimeoutTasks.clear();
    }

    /**
     * 重置设备超时任务
     * @param deviceId 设备ID
     * @param ip 设备IP
     */
    public void resetDeviceTimeoutTask(String deviceId, String ip) {
        // 取消原定时器
        ScheduledFuture<?> oldTask = deviceTimeoutTasks.get(deviceId);
        if (oldTask != null) {
            oldTask.cancel(false);
        }

        // 重新设置2分钟定时器
        ScheduledFuture<?> timeoutTask = scheduler.schedule(() -> {
            handleDeviceTimeout(deviceId, ip);
        }, 2, TimeUnit.MINUTES);

        deviceTimeoutTasks.put(deviceId, timeoutTask);
    }

    /**
     * 移除设备超时任务
     * @param deviceId 设备ID
     */
    public void removeDeviceTimeoutTask(String deviceId) {
        ScheduledFuture<?> oldTask = deviceTimeoutTasks.get(deviceId);
        if (oldTask != null) {
            oldTask.cancel(false);
        }
        deviceTimeoutTasks.remove(deviceId);
    }

    /**
     * 处理设备超时
     * @param deviceId 设备ID
     * @param ip 设备IP
     */
    private void handleDeviceTimeout(String deviceId, String ip) {
        log.warn("【设备离线】超过2分钟无心跳：{}", deviceId);
        // 1.更新设备状态
        Device device = deviceService.selectDeviceByDeviceCode(deviceId);
        if (device != null) {
            device.setStatus(0);
            deviceService.updateDevice(device);
        } else {
            log.warn("【设备离线】设备不存在：{}", deviceId);
        }

        // 2. 删除Redis中设备映射
        removeIpDeviceMapping(ip);

        // 3. 删除ctx
        deviceCommunicationService.removeDeviceContext(deviceId);

        // 4. 删除定时任务
        resetDeviceTimeoutTask(deviceId, ip);
    }

    private void removeIpDeviceMapping(String ip) {
        String redisKey = "ip:device:" + ip;
        stringRedisTemplate.delete(redisKey);
    }
}