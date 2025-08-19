package com.ruoyi.device.service;

import io.netty.channel.ChannelHandlerContext;

public interface IDeviceCommunicationService {

    /**
     * 注册设备连接上下文
     * @param deviceCode 设备编码
     * @param ctx 连接上下文
     */
    void registerDeviceContext(String deviceCode, ChannelHandlerContext ctx);

    /**
     * 移除设备连接上下文
     * @param deviceCode 设备编码
     */
    void removeDeviceContext(String deviceCode);

    /**
     * 向设备发送消息并等待响应
     * @param deviceCode 设备编码
     * @param message 消息内容
     * @param timeout 超时时间(秒)
     * @return 设备响应内容
     */
    String sendCommand(String deviceCode, String message, int timeout) throws Exception;

    /**
     * 处理设备响应
     * @param deviceCode 设备编码
     * @param response 响应内容
     */
    void handleDeviceResponse(String deviceCode, String response);

    /**
     * 清除所有设备连接上下文
     */
    void clearAllDeviceContext();
}
