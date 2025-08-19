package com.ruoyi.device.config;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.socket.config.annotation.EnableWebSocket;
import org.springframework.web.socket.config.annotation.WebSocketConfigurer;
import org.springframework.web.socket.config.annotation.WebSocketHandlerRegistry;

import com.ruoyi.device.websocket.DeviceDataWebSocketHandler;

/**
 * WebSocket配置类
 * 
 * @author ruoyi
 */
@Configuration
public class WebSocketConfig implements WebSocketConfigurer {
    
    @Autowired
    private DeviceDataWebSocketHandler deviceDataWebSocketHandler;
    
    @Override
    public void registerWebSocketHandlers(WebSocketHandlerRegistry registry) {
        // 注册设备数据WebSocket处理器，并允许跨域访问
        registry.addHandler(deviceDataWebSocketHandler, "/websocket/device")
                .setAllowedOrigins("*");
    }
} 