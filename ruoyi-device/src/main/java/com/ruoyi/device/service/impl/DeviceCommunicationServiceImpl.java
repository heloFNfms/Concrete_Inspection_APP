package com.ruoyi.device.service.impl;


import com.ruoyi.device.service.IDeviceCommunicationService;
import io.netty.channel.ChannelFuture;
import io.netty.channel.ChannelHandlerContext;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Service;

import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.TimeUnit;

@Service
public class DeviceCommunicationServiceImpl implements IDeviceCommunicationService {

    @Autowired
    private StringRedisTemplate stringRedisTemplate;

    // 存储设备通信上下文的映射
    private static final ConcurrentHashMap<String, ChannelHandlerContext> deviceContextMap = new ConcurrentHashMap<>();

    // 存储请求响应的映射
    private static final ConcurrentHashMap<String, CompletableFuture<String>> requestResponseMap = new ConcurrentHashMap<>();

    /**
     * 注册设备连接上下文
     * @param deviceCode 设备编码
     * @param ctx 连接上下文
     */
    @Override
    public void registerDeviceContext(String deviceCode, ChannelHandlerContext ctx) {
        deviceContextMap.put(deviceCode, ctx);
    }

    /**
     * 移除设备连接上下文
     * @param deviceCode 设备编码
     */
    @Override
    public void removeDeviceContext(String deviceCode) {
        deviceContextMap.remove(deviceCode);
    }

    /**
     * 向设备发送消息并等待响应
     * @param deviceCode 设备编码
     * @param message 消息内容
     * @param timeout 超时时间(秒)
     * @return 设备响应内容
     */
    @Override
    public String sendCommand(String deviceCode, String message, int timeout) throws Exception {
        ChannelHandlerContext ctx = deviceContextMap.get(deviceCode);
        if (ctx == null) {
            // 尝试从Redis中获取设备IP并重新建立连接
            throw new Exception("设备未连接: " + deviceCode);
        }

        // 创建响应Future
        CompletableFuture<String> responseFuture = new CompletableFuture<>();
        String requestId = deviceCode + "_" + System.currentTimeMillis();
        requestResponseMap.put(requestId, responseFuture);

        try {
            // 发送消息
            ChannelFuture future = ctx.writeAndFlush(message);

            // 等待指定时间获取响应
            return responseFuture.get(timeout, TimeUnit.SECONDS);
        } finally {
            requestResponseMap.remove(requestId);
        }
    }

    /**
     * 处理设备响应
     * @param deviceCode 设备编码
     * @param response 响应内容
     */
    @Override
    public void handleDeviceResponse(String deviceCode, String response) {
        // 查找是否有正在等待该设备响应的请求
        for (String requestId : requestResponseMap.keySet()) {
            if (requestId.startsWith(deviceCode + "_")) {
                CompletableFuture<String> future = requestResponseMap.get(requestId);
                if (future != null) {
                    future.complete(response);
                }
            }
        }
    }

    @Override
    public void clearAllDeviceContext() {
        deviceContextMap.clear();
        requestResponseMap.clear();
    }


}