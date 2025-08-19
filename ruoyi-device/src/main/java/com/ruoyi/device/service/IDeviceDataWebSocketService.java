package com.ruoyi.device.service;

import com.ruoyi.device.domain.DeviceFullData;

/**
 * 设备数据WebSocket服务接口
 * 
 * @author ruoyi
 */
public interface IDeviceDataWebSocketService {

    /**
     * 获取设备完整数据
     * 
     * @param deviceId 设备ID
     * @return 设备完整数据
     */
    public DeviceFullData getDeviceFullData(Long deviceId);

    /**
     * 向客户端发送设备数据
     * 
     * @param deviceId 设备ID
     * @param sessionId WebSocket会话ID
     */
    public void sendDeviceData(Long deviceId, String sessionId);
    
    /**
     * 向所有订阅指定设备的客户端推送数据
     * 
     * @param deviceId 设备ID
     */
    public void broadcastDeviceData(Long deviceId);
    
    /**
     * 添加设备订阅
     * 
     * @param deviceId 设备ID
     * @param sessionId WebSocket会话ID
     */
    public void addDeviceSubscription(Long deviceId, String sessionId);
    
    /**
     * 移除设备订阅
     * 
     * @param deviceId 设备ID
     * @param sessionId WebSocket会话ID
     */
    public void removeDeviceSubscription(Long deviceId, String sessionId);
    
    /**
     * 清除会话的所有订阅
     * 
     * @param sessionId WebSocket会话ID
     */
    public void clearSessionSubscriptions(String sessionId);
} 