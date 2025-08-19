package com.ruoyi.device.tcp.handler;

import com.ruoyi.device.domain.Device;
import com.ruoyi.device.service.IDeviceCommunicationService;
import com.ruoyi.device.service.IDeviceService;
import com.ruoyi.device.tcp.manager.DeviceTimeoutTaskManager;
import io.netty.channel.ChannelHandler;
import io.netty.channel.ChannelHandlerContext;
import io.netty.handler.codec.http.websocketx.TextWebSocketFrame;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;

import java.net.InetSocketAddress;
import java.time.Duration;
import java.util.Map;
import java.util.concurrent.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Component
@ChannelHandler.Sharable
public class HeartHandler {

    private static final Logger log = LoggerFactory.getLogger(HeartHandler.class);
    private static final Pattern DEVICE_ID_PATTERN = Pattern.compile("\\[(\\w+)]");

    // 管理每个设备的定时器（deviceId -> 定时任务）
    @Autowired
    private DeviceTimeoutTaskManager timeoutTaskManager;

    @Autowired
    private IDeviceService deviceService;

    @Autowired
    private StringRedisTemplate stringRedisTemplate;

    @Autowired
    private IDeviceCommunicationService deviceCommunicationService;

    private String extractDeviceId(String msg) {
        Matcher matcher = DEVICE_ID_PATTERN.matcher(msg);
        if (matcher.find()) {
            return matcher.group(1);
        }
        return null;
    }

    /**
     * 处理上线帧或心跳帧
     */
    private void handleHeartbeatOrOnline(String deviceId,String ip) {
        log.info("【设备心跳刷新】{}", deviceId);

        // 刷新缓存
        cacheIpDeviceMapping(ip,deviceId);

        // 重置原定时器
        timeoutTaskManager.resetDeviceTimeoutTask(deviceId, ip);
    }

    public void handle(String msg, ChannelHandlerContext ctx) {
        if (msg == null) {
            log.warn("【心跳/上线】格式错误：{}", msg);
            return;
        }

        if (msg.startsWith("@@@")) {
            // 硬件没做中括号
//            String deviceId = extractDeviceId(msg);
            String deviceId = msg.substring(3);
            // deviceCode
            if (deviceId != null) {
                log.info("【上线帧】设备上线：{}", deviceId);
                // 获取远程IP
                String ip = ((InetSocketAddress) ctx.channel().remoteAddress()).getAddress().getHostAddress();

                Device device = deviceService.selectDeviceByDeviceCode(deviceId);
                if(device != null){
                    device.setStatus(1);

                    // 修改MySQL中的在线状态为1
                    deviceService.updateDevice(device);

                    // 设备上线处理
                    handleHeartbeatOrOnline(deviceId,ip);

                }else{
                    log.info("【上线帧】设备不存在现在开始新建设备：{}", deviceId);
                    // 新增设备
                    device = new Device();
                    device.setDeviceCode(deviceId);
                    device.setDeviceName(deviceId);
                    device.setStatus(1);
                    deviceService.insertDevice(device);
                    log.info("【上线帧】设备已保存：{}", deviceId);

                    // 存入Redis，设置2分钟过期时间
                    cacheIpDeviceMapping(ip,deviceId);

                    handleHeartbeatOrOnline(deviceId,ip);
                }
                // 将设备ctx 缓存起来，方便后续使用
                deviceCommunicationService.registerDeviceContext(deviceId, ctx);
            }
        } else if (msg.startsWith("$$$")) {
            String deviceId = msg.substring(3);
            String ip = ((InetSocketAddress) ctx.channel().remoteAddress()).getAddress().getHostAddress();
            if (deviceId != null) {
                log.info("【心跳帧】设备心跳：{}", deviceId);
                // 心跳处理
                handleHeartbeatOrOnline(deviceId,ip);
            }
        } else if (msg.startsWith("<") && msg.endsWith(">")){
            String ip = ((InetSocketAddress) ctx.channel().remoteAddress()).getAddress().getHostAddress();
            handleHeartbeatOrOnline(getDeviceCodeByIp(ip),ip);
        }else {
            log.warn("【未知帧】{}", msg);
        }
    }

    private void cacheIpDeviceMapping(String ip, String deviceId) {
        String redisKey = "ip:device:" + ip;
        stringRedisTemplate.opsForValue().set(redisKey, deviceId, Duration.ofMinutes(5));
    }

    private void removeIpDeviceMapping(String ip) {
        String redisKey = "ip:device:" + ip;
        stringRedisTemplate.delete(redisKey);
    }

    private String getDeviceCodeByIp(String ip) {
        String redisKey = "ip:device:" + ip;
        return stringRedisTemplate.opsForValue().get(redisKey);
    }
}
