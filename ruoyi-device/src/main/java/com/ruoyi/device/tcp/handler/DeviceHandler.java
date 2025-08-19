package com.ruoyi.device.tcp.handler;

import com.ruoyi.device.service.IDeviceCommunicationService;
import io.netty.channel.ChannelHandler;
import io.netty.channel.ChannelHandlerContext;
import io.netty.channel.SimpleChannelInboundHandler;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

@Component
@ChannelHandler.Sharable
public class DeviceHandler extends SimpleChannelInboundHandler<String> {

    private static final Logger log = LoggerFactory.getLogger(DeviceHandler.class);

    @Autowired
    private HeartHandler heartHandler;

    @Autowired
    private DataHandler dataHandler;

    @Autowired
    private ResponseHandler responseHandler;

    /**
     * 设备连接上线时的处理逻辑
     */
    @Override
    public void channelActive(ChannelHandlerContext ctx) {
        String remoteAddress = ctx.channel().remoteAddress().toString();
        log.info("【设备上线】连接建立：{}", remoteAddress);
    }

    /**
     * 设备断开连接时的处理逻辑
     */
    @Override
    public void channelInactive(ChannelHandlerContext ctx) {
        String remoteAddress = ctx.channel().remoteAddress().toString();
        log.info("【设备下线】连接断开：{}", remoteAddress);
    }

    @Override
    protected void channelRead0(ChannelHandlerContext ctx, String msg) {
        msg = msg.trim();  // 去除前后空格

        // 添加接收日志
        String remoteAddress = ctx.channel().remoteAddress().toString();
        log.info("【接收命令】来自 {} 的消息：{}", remoteAddress, msg);

        if (msg.startsWith("@@@") || msg.startsWith("$$$")) {
            heartHandler.handle(msg, ctx);
        } else if(msg.startsWith("<REQ") || msg.startsWith("<CFG")){
            responseHandler.handle(msg, ctx);
        } else if (msg.startsWith("<") && msg.endsWith(">")) {
            heartHandler.handle(msg, ctx);
            dataHandler.handle(msg, ctx);
        } else {
            log.warn("【未知帧】收到无法识别内容：{}", msg);
        }
    }
}
