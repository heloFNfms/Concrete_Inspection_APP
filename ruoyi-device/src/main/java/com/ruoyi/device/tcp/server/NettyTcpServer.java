package com.ruoyi.device.tcp.server;


import com.ruoyi.device.service.IDeviceCommunicationService;
import com.ruoyi.device.tcp.handler.TcpServerInitializer;
import io.netty.bootstrap.ServerBootstrap;
import io.netty.channel.ChannelFuture;
import io.netty.channel.EventLoopGroup;
import io.netty.channel.nio.NioEventLoopGroup;
import io.netty.channel.socket.nio.NioServerSocketChannel;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.annotation.PostConstruct;
import javax.annotation.PreDestroy;

@Component
public class NettyTcpServer {

    @Autowired
    private TcpServerInitializer tcpServerInitializer;

    @Autowired
    private IDeviceCommunicationService deviceCommunicationService;

    @Value("${netty.port}")
    private int port;

    private EventLoopGroup bossGroup;
    private EventLoopGroup workerGroup;
    private ChannelFuture serverFuture;

    @PostConstruct
    public void start() {
        new Thread(() -> {
            bossGroup = new NioEventLoopGroup(1);
            workerGroup = new NioEventLoopGroup();
            try {
                ServerBootstrap b = new ServerBootstrap();
                b.group(bossGroup, workerGroup)
                        .channel(NioServerSocketChannel.class)
                        .childHandler(tcpServerInitializer);

                serverFuture = b.bind(port).sync();
                System.out.println("✅ Netty TCP Server started on port: " + port);

                serverFuture.channel().closeFuture().sync(); // 阻塞直到关闭
            } catch (Exception e) {
                System.err.println("Netty TCP 启动失败：" + e.getMessage());
            } finally {
                shutdown(); // 确保即使异常也能优雅关机
            }
        }, "Netty-TCP-Server-Thread").start();
    }

    @PreDestroy
    public void shutdown() {
        try {
            if (serverFuture != null && serverFuture.channel().isOpen()) {
                serverFuture.channel().close().sync(); // 关闭 channel
            }
            if (bossGroup != null) {
                bossGroup.shutdownGracefully().sync();
            }
            if (workerGroup != null) {
                workerGroup.shutdownGracefully().sync();
            }
            // 去除所有通讯
            deviceCommunicationService.clearAllDeviceContext();

            System.out.println("🛑 Netty TCP Server stopped gracefully.");
        } catch (Exception ignored) {
            // 静默处理，避免打印堆栈
        }
    }
}