package com.ruoyi.device.websocket;

import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.TextWebSocketHandler;
import org.springframework.web.util.UriComponentsBuilder;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.device.service.impl.DeviceDataWebSocketServiceImpl;

/**
 * 设备数据WebSocket处理器
 * 
 * @author ruoyi
 */
@Component
public class DeviceDataWebSocketHandler extends TextWebSocketHandler {
    private static final Logger log = LoggerFactory.getLogger(DeviceDataWebSocketHandler.class);

    @Autowired
    private DeviceDataWebSocketServiceImpl deviceDataWebSocketService;

    private ObjectMapper objectMapper = new ObjectMapper();

    /**
     * 处理WebSocket连接建立
     */
    @Override
    public void afterConnectionEstablished(WebSocketSession session) throws Exception {
        log.info("WebSocket连接已建立: {}", session.getId());
        
        // 注册会话
        deviceDataWebSocketService.registerSession(session);
        
        // 解析请求参数中的设备ID，如果有则自动订阅
        String query = session.getUri().getQuery();
        if (StringUtils.isNotEmpty(query)) {
            Map<String, String> params = UriComponentsBuilder.newInstance().query(query).build().getQueryParams().toSingleValueMap();
            String deviceIdStr = params.get("deviceId");
            if (StringUtils.isNotEmpty(deviceIdStr)) {
                try {
                    Long deviceId = Long.parseLong(deviceIdStr);
                    deviceDataWebSocketService.addDeviceSubscription(deviceId, session.getId());
                    deviceDataWebSocketService.sendDeviceData(deviceId, session.getId());
                    log.info("自动订阅设备数据，设备ID: {}", deviceId);
                } catch (NumberFormatException e) {
                    log.error("解析设备ID失败: {}", deviceIdStr);
                }
            }
        }
    }

    /**
     * 处理WebSocket文本消息
     */
    @Override
    protected void handleTextMessage(WebSocketSession session, TextMessage message) throws Exception {
        String payload = message.getPayload();
        log.info("收到消息: {}", payload);
        
        try {
            JsonNode node = objectMapper.readTree(payload);
            String action = node.path("action").asText();
            
            switch (action) {
                case "subscribe":
                    handleSubscribe(session, node);
                    break;
                case "unsubscribe":
                    handleUnsubscribe(session, node);
                    break;
                case "getDevice":
                    handleGetDevice(session, node);
                    break;
                default:
                    log.warn("未知的操作: {}", action);
            }
        } catch (Exception e) {
            log.error("处理消息出错: ", e);
        }
    }

    /**
     * 处理订阅设备数据
     */
    private void handleSubscribe(WebSocketSession session, JsonNode node) {
        Long deviceId = node.path("deviceId").asLong(0);
        if (deviceId > 0) {
            deviceDataWebSocketService.addDeviceSubscription(deviceId, session.getId());
            deviceDataWebSocketService.sendDeviceData(deviceId, session.getId());
            log.info("订阅设备数据，设备ID: {}", deviceId);
        }
    }

    /**
     * 处理取消订阅设备数据
     */
    private void handleUnsubscribe(WebSocketSession session, JsonNode node) {
        Long deviceId = node.path("deviceId").asLong(0);
        if (deviceId > 0) {
            deviceDataWebSocketService.removeDeviceSubscription(deviceId, session.getId());
            log.info("取消订阅设备数据，设备ID: {}", deviceId);
        }
    }

    /**
     * 处理获取设备数据
     */
    private void handleGetDevice(WebSocketSession session, JsonNode node) {
        Long deviceId = node.path("deviceId").asLong(0);
        if (deviceId > 0) {
            deviceDataWebSocketService.sendDeviceData(deviceId, session.getId());
            log.info("获取设备数据，设备ID: {}", deviceId);
        }
    }

    /**
     * 处理WebSocket连接关闭
     */
    @Override
    public void afterConnectionClosed(WebSocketSession session, CloseStatus status) throws Exception {
        log.info("WebSocket连接已关闭: {}, 状态: {}", session.getId(), status);
        deviceDataWebSocketService.clearSessionSubscriptions(session.getId());
    }

    /**
     * 处理WebSocket传输错误
     */
    @Override
    public void handleTransportError(WebSocketSession session, Throwable exception) throws Exception {
        log.error("WebSocket传输错误: {}", session.getId(), exception);
    }

    @Override
    public boolean supportsPartialMessages() {
        return false;
    }
} 