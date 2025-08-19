package com.ruoyi.device.service.impl;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.device.domain.Device;
import com.ruoyi.device.domain.DeviceFullData;
import com.ruoyi.device.domain.DeviceFullData.PileFullData;
import com.ruoyi.device.domain.DeviceFullData.PointFullData;
import com.ruoyi.device.domain.DeviceOil;
import com.ruoyi.device.domain.Pile;
import com.ruoyi.device.domain.PileIndoor;
import com.ruoyi.device.domain.PilePoint;
import com.ruoyi.device.domain.SensorData;
import com.ruoyi.device.service.IDeviceDataWebSocketService;
import com.ruoyi.device.service.IDeviceOilService;
import com.ruoyi.device.service.IDeviceService;
import com.ruoyi.device.service.IPileIndoorService;
import com.ruoyi.device.service.IPilePointService;
import com.ruoyi.device.service.IPileService;
import com.ruoyi.device.service.ISensorDataService;
import com.ruoyi.device.service.IAlarmRecordService;
import com.ruoyi.device.domain.AlarmRecord;

/**
 * 设备数据WebSocket服务实现
 * 
 * @author ruoyi
 */
@Service
public class DeviceDataWebSocketServiceImpl implements IDeviceDataWebSocketService {
    private static final Logger log = LoggerFactory.getLogger(DeviceDataWebSocketServiceImpl.class);

    @Autowired
    private IDeviceService deviceService;

    @Autowired
    private IPileService pileService;

    @Autowired
    private IPilePointService pilePointService;

    @Autowired
    private ISensorDataService sensorDataService;
    
    @Autowired
    private IDeviceOilService deviceOilService;
    
    @Autowired
    private IPileIndoorService pileIndoorService;

    @Autowired
    private IAlarmRecordService alarmRecordService;

    private ObjectMapper objectMapper = new ObjectMapper();

    // 设备订阅关系: Map<设备ID, 订阅该设备的会话ID列表>
    private Map<Long, List<String>> deviceSubscriptions = new ConcurrentHashMap<>();

    // 会话信息: Map<会话ID, WebSocketSession>
    private Map<String, WebSocketSession> sessions = new ConcurrentHashMap<>();

    /**
     * 获取设备完整数据
     * 
     * @param deviceId 设备ID
     * @return 设备完整数据
     */
    @Override
    public DeviceFullData getDeviceFullData(Long deviceId) {
        DeviceFullData deviceFullData = new DeviceFullData();

        // 获取设备基本信息
        Device device = deviceService.selectDeviceByDeviceId(deviceId);
        if (device == null) {
            return null;
        }
        deviceFullData.setDevice(device);
        
        // 获取设备最新油量数据
        DeviceOil latestOil = deviceOilService.selectLatestDeviceOilByDeviceId(deviceId);
        deviceFullData.setLatestOil(latestOil);

        // 查询该设备下的所有基桩
        Pile pileQuery = new Pile();
        pileQuery.setDeviceId(deviceId);
        List<Pile> piles = pileService.selectPileList(pileQuery);

        // 封装基桩及点位数据
        List<PileFullData> pileFullDataList = new ArrayList<>();
        for (Pile pile : piles) {
            PileFullData pileFullData = new PileFullData();
            pileFullData.setPile(pile);
            
            // 获取基桩最新室内环境数据
            PileIndoor latestIndoor = pileIndoorService.selectLatestPileIndoorByPileId(pile.getPileId());
            pileFullData.setLatestIndoor(latestIndoor);

            // 查询该基桩下每个orderNum的最新点位数据
            List<PilePoint> latestPoints = pilePointService.selectLatestPilePointByPileId(pile.getPileId());

            // 封装点位及传感器数据
            List<PointFullData> pointFullDataList = new ArrayList<>();
            for (PilePoint point : latestPoints) {
                PointFullData pointFullData = new PointFullData();
                pointFullData.setPoint(point);

                // 获取该点位的最新传感器数据
                SensorData latestData = sensorDataService.selectLatestSensorDataByPointId(point.getPointId());
                pointFullData.setLatestData(latestData);

                pointFullDataList.add(pointFullData);
            }

            pileFullData.setPoints(pointFullDataList);
            pileFullDataList.add(pileFullData);
        }

        deviceFullData.setPiles(pileFullDataList);
        
        // 获取设备相关的报警记录
        List<AlarmRecord> alarms = alarmRecordService.selectAlarmRecordByDeviceId(deviceId);
        deviceFullData.setAlarms(alarms);
        
        return deviceFullData;
    }

    /**
     * 向客户端发送设备数据
     * 
     * @param deviceId 设备ID
     * @param sessionId WebSocket会话ID
     */
    @Override
    public void sendDeviceData(Long deviceId, String sessionId) {
        WebSocketSession session = sessions.get(sessionId);
        if (session == null || !session.isOpen()) {
            log.error("无法发送数据，会话已关闭或不存在: {}", sessionId);
            return;
        }

        try {
            DeviceFullData deviceData = getDeviceFullData(deviceId);
            if (deviceData != null) {
                String message = objectMapper.writeValueAsString(deviceData);
                session.sendMessage(new TextMessage(message));
            } else {
                log.error("未找到设备数据: {}", deviceId);
            }
        } catch (IOException e) {
            log.error("发送设备数据失败: ", e);
        }
    }

    /**
     * 向所有订阅指定设备的客户端推送数据
     * 
     * @param deviceId 设备ID
     */
    @Override
    public void broadcastDeviceData(Long deviceId) {
        List<String> sessionIds = deviceSubscriptions.get(deviceId);
        if (sessionIds == null || sessionIds.isEmpty()) {
            return;
        }

        DeviceFullData deviceData = getDeviceFullData(deviceId);
        if (deviceData == null) {
            log.error("广播设备数据失败，未找到设备: {}", deviceId);
            return;
        }

        String message;
        try {
            message = objectMapper.writeValueAsString(deviceData);
        } catch (IOException e) {
            log.error("序列化设备数据失败: ", e);
            return;
        }

        List<String> invalidSessions = new ArrayList<>();
        for (String sessionId : sessionIds) {
            WebSocketSession session = sessions.get(sessionId);
            if (session == null || !session.isOpen()) {
                invalidSessions.add(sessionId);
                continue;
            }

            try {
                session.sendMessage(new TextMessage(message));
            } catch (IOException e) {
                log.error("发送设备数据到会话 {} 失败: ", sessionId, e);
                invalidSessions.add(sessionId);
            }
        }

        // 清理失效的会话
        for (String sessionId : invalidSessions) {
            clearSessionSubscriptions(sessionId);
        }
    }

    /**
     * 添加设备订阅
     * 
     * @param deviceId 设备ID
     * @param sessionId WebSocket会话ID
     */
    @Override
    public void addDeviceSubscription(Long deviceId, String sessionId) {
        deviceSubscriptions.computeIfAbsent(deviceId, k -> new CopyOnWriteArrayList<>()).add(sessionId);
    }

    /**
     * 移除设备订阅
     * 
     * @param deviceId 设备ID
     * @param sessionId WebSocket会话ID
     */
    @Override
    public void removeDeviceSubscription(Long deviceId, String sessionId) {
        List<String> sessionIds = deviceSubscriptions.get(deviceId);
        if (sessionIds != null) {
            sessionIds.remove(sessionId);
            if (sessionIds.isEmpty()) {
                deviceSubscriptions.remove(deviceId);
            }
        }
    }

    /**
     * 清除会话的所有订阅
     * 
     * @param sessionId WebSocket会话ID
     */
    @Override
    public void clearSessionSubscriptions(String sessionId) {
        sessions.remove(sessionId);
        
        // 从所有设备订阅中移除此会话
        for (Map.Entry<Long, List<String>> entry : deviceSubscriptions.entrySet()) {
            List<String> sessionIds = entry.getValue();
            sessionIds.remove(sessionId);
            if (sessionIds.isEmpty()) {
                deviceSubscriptions.remove(entry.getKey());
            }
        }
    }

    /**
     * 注册WebSocket会话
     * 
     * @param session WebSocket会话
     */
    public void registerSession(WebSocketSession session) {
        if (session != null && StringUtils.isNotEmpty(session.getId())) {
            sessions.put(session.getId(), session);
        }
    }
} 