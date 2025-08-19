package com.ruoyi;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.autoconfigure.jdbc.DataSourceAutoConfiguration;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.web.socket.config.annotation.EnableWebSocket;


import javax.annotation.PostConstruct;
import javax.sql.DataSource;
import java.net.InetSocketAddress;

/**
 * 启动程序
 *
 * @author ruoyi
 */
@EnableScheduling
@EnableWebSocket
@SpringBootApplication(exclude = {DataSourceAutoConfiguration.class})
public class RuoYiApplication implements CommandLineRunner {

    public static void main(String[] args) {
        // System.setProperty("spring.devtools.restart.enabled", "false");
        SpringApplication.run(RuoYiApplication.class, args);
        System.out.println("(♥◠‿◠)ﾉﾞ  若依启动成功   ლ(´ڡ`ლ)ﾞ  \n" +
                " .-------.       ____     __        \n" +
                " |  _ _   \\      \\   \\   /  /    \n" +
                " | ( ' )  |       \\  _. /  '       \n" +
                " |(_ o _) /        _( )_ .'         \n" +
                " | (_,_).' __  ___(_ o _)'          \n" +
                " |  |\\ \\  |  ||   |(_,_)'         \n" +
                " |  | \\ `'   /|   `-'  /           \n" +
                " |  |  \\    /  \\      /           \n" +
                " ''-'   `'-'    `-..-'              ");
    }


    @Override
    public void run(String... args) throws Exception {
        //启动TCP服务
//        InetSocketAddress tcpAddress = new InetSocketAddress(DefaultConstants.SOCKET_IP,DefaultConstants.TCP_SOCKET_PORT);
        //启动udp服务
/*        InetSocketAddress udpAddress = new InetSocketAddress(DefaultConstants.SOCKET_IP, DefaultConstants.UDP_SOCKET_PORT);
        nettyUdpServer.start(udpAddress);*/
    }
}
