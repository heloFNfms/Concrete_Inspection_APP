package com.ruoyi.device.tcp.handler;

import com.ruoyi.device.service.IDeviceCommunicationService;
import groovy.transform.AutoClone;
import io.netty.channel.ChannelHandler;
import io.netty.channel.ChannelHandlerContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;

import java.net.InetSocketAddress;
import java.time.Duration;

@Component
@ChannelHandler.Sharable
public class ResponseHandler {

    private static final Logger log = LoggerFactory.getLogger(ResponseHandler.class);

    @Autowired
    private StringRedisTemplate stringRedisTemplate;

    @Autowired
    private IDeviceCommunicationService deviceCommunicationService;

    public void handle(String msg, ChannelHandlerContext ctx) {
        // 获取设备SN
        String ip = ((InetSocketAddress) ctx.channel().remoteAddress()).getAddress().getHostAddress();
        String deviceCode = getDeviceCodeByIp(ip);

        if(deviceCode != null) {
            deviceCommunicationService.handleDeviceResponse(deviceCode, msg);
        }else{
            log.info("【响应帧】设备不存在：{}", ip);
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
