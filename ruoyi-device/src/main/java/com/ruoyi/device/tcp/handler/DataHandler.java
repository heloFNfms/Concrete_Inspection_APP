package com.ruoyi.device.tcp.handler;

import com.ruoyi.device.domain.*;
import com.ruoyi.device.service.*;
import io.netty.channel.ChannelHandler;
import io.netty.channel.ChannelHandlerContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.net.InetSocketAddress;
import java.text.MessageFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

@Component
@ChannelHandler.Sharable
public class DataHandler {

    private static final Logger log = LoggerFactory.getLogger(DataHandler.class);

    @Autowired
    private IPilePointService pilePointService;

    @Autowired
    private IPileService pileService;

    @Autowired
    private IDeviceService deviceService;

    @Autowired
    private IDeviceOilService deviceOilService;

    @Autowired
    private StringRedisTemplate redisTemplate;

    @Autowired
    private IAlarmRecordService alarmRecordService;

    @Autowired
    private IPileIndoorService pileIndoorService;

    @Value("${pile.use-sub-table:false}")
    private boolean pileUseSubTable;

    @Value("${device.oil.use-sub-table:false}")
    private boolean oilUseSubTable;

    public void handle(String msg, ChannelHandlerContext ctx) {
        // 例子：<A,00,24.5-6,24.3-6,24.5-6,10,20.0,32>
        log.info("【数据帧】收到数据帧：{}", msg);
        String ip = ((InetSocketAddress) ctx.channel().remoteAddress()).getAddress().getHostAddress();
        log.info("【数据帧】设备IP：{}", ip);

        String frame = msg.substring(1, msg.length() - 1); // 去掉尖括号
        String[] parts = frame.split(",");

        if (parts.length < 3) {
            log.warn("【数据帧】数据字段不足：{}", msg);
            return;
        }

        String basePile = parts[0];
        String functionCode = parts[1];
        String content = "";
        String deviceCode = getDeviceCodeByIp(ip);
        Long deviceId = deviceService.selectDeviceByDeviceCode(deviceCode).getDeviceId();

        log.info("【数据帧解析】基桩号：{}，功能码：{}，其余数据：{}", basePile, functionCode, String.join(",", parts));
        switch (functionCode) {
            case "00":
                // 解析温度、电量、CO、湿度等
                List<Double> tempertures = new ArrayList<>();
                List<Double> batteryLevels = new ArrayList<>();

                BigDecimal latitude = new BigDecimal(parts[2]);
                log.info("【数据帧解析】纬度：{}", latitude);
                BigDecimal longitude = new BigDecimal(parts[3]);
                log.info("【数据帧解析】经度：{}", longitude);

                BigDecimal oilLevel = new BigDecimal(parts[4]);
                log.info("【数据帧解析】油量：{}%", oilLevel);

                // 温度传感器深度 i
                for (int i = 0; i < 6;i++) {
                    Double tempDepth = Double.parseDouble(parts[i + 5].split("-")[0]);
                    Double batteryDepth = Double.parseDouble(parts[i + 5].split("-")[1]);
                    tempertures.add(tempDepth);
                    batteryLevels.add(batteryDepth);
                    log.info("【数据帧解析】温度传感器(深度{})- 温度:{} - 电池:{}", i, tempDepth, batteryDepth);
                }

                // 获取CO浓度
                BigDecimal co = new BigDecimal(parts[11]);
                log.info("【数据帧解析】CO传感器- 浓度:{}", co);

                // 获取室内温度
                BigDecimal roomTemp = new BigDecimal(parts[12]);
                log.info("【数据帧解析】室内温度:{}", roomTemp);

                // 获取室内湿度
                BigDecimal roomHumidity = new BigDecimal(parts[13]);
                log.info("【数据帧解析】室内湿度:{}", roomHumidity);



                // 设备油量上报
                DeviceOil deviceOil = new DeviceOil();
                deviceOil.setDeviceId(deviceId);
                deviceOil.setOilLevel(oilLevel);
                deviceOil.setRecordTime(new Date());
                deviceOil.setCreateTime(new Date());
                if (oilUseSubTable){
                    deviceOilService.insertDeviceOilWithSubTable(deviceOil);
                }else{
                    deviceOilService.insertDeviceOil(deviceOil);
                }

                // 基柱入库
                do {
                    Pile pile = pileService.selectPileByPileCode(getDeviceCodeByIp(ip)+"-"+basePile);
                    if (pile != null) {
                        // 更新基桩信息
                        pile.setLongitude(longitude);
                        pile.setLatitude(latitude);
                        pileService.updatePile(pile);

                        Long pileId = pile.getPileId();

                        for(int i = 0; i < 6; i++){
                            PilePoint pilePoint = new PilePoint();
                            pilePoint.setPileId(pileId);
                            pilePoint.setConcreteTemp(tempertures.get(i));
                            pilePoint.setBatteryLevel(batteryLevels.get(i));
                            pilePoint.setOrderNum(i+1);
                            pilePoint.setStatus("0");
                            pilePoint.setCreateTime(new Date());
                            // 判断是否需要分表
                            if(pileUseSubTable){
                                pilePointService.insertPilePointWithSubTable(pilePoint);
                            }else{
                                pilePointService.insertPilePoint(pilePoint);
                            }
                        }

                        // 室内信息上传
                        PileIndoor pileIndoor = new PileIndoor();
                        pileIndoor.setIndoorTemp(roomTemp);
                        pileIndoor.setIndoorHumidity(roomHumidity);
                        pileIndoor.setPileId(pileId);
                        pileIndoor.setRecordTime(new Date());
                        pileIndoor.setCoLevel(co);
                        pileIndoor.setCreateTime(new Date());
                        if (pileUseSubTable){
                            pileIndoorService.insertPileIndoorWithSubTable(pileIndoor);
                        }else{
                            pileIndoorService.insertPileIndoor(pileIndoor);
                        }
                        break;
                    } else {
                        // 插入新基桩
                        pile = new Pile();
                        pile.setLatitude(latitude);
                        pile.setLongitude(longitude);
                        pile.setDeviceId(deviceId);
                        pile.setPileCode(getDeviceCodeByIp(ip)+"-"+basePile);
                        pileService.insertPile(pile);
                    }
                } while (true);
                break;
            case "01":
                content = MessageFormat.format("编号为{0}的混凝土温度传感器电量过低: 剩余{1}",
                        parts[2].contains(">") ? parts[2].split(">")[0] : parts[2]);
                log.info("【设备报警】"+content);
                alarmUpload(content, functionCode, basePile, deviceCode);
                break;
            case "02":
                content = MessageFormat.format("室温异常（高于或低于设定阈值），长时间报警注意检查硬件异常或暖棚保暖密封性:当前室温{0}",
                        parts[2].contains(">") ? parts[2].split(">")[0] : parts[2]);
                log.info("【设备报警】"+content);
                alarmUpload(content, functionCode, basePile, deviceCode);
                break;
            case "03":
                content = MessageFormat.format("发电机油桶油量剩余不足，提示补充燃料: 剩余{0}%",
                        parts[2].contains(">") ? parts[2].split(">")[0] : parts[2]);
                log.info("【设备报警】"+content);
                alarmUpload(content, functionCode, basePile, deviceCode);
                break;
            case "04":
                content = MessageFormat.format("棚内浓度达到{0}ppm，注意通风防止中毒",
                        parts[2].contains(">") ? parts[2].split(">")[0] : parts[2]);
                log.info("【设备报警】"+content);
                alarmUpload(content, functionCode, basePile, deviceCode);
                break;
            case "05":
                content = MessageFormat.format("{0}定位异常", parts[2].contains(">") ?
                        parts[2].split(">")[0] : parts[2]);
                log.info("【设备报警】"+content);
                alarmUpload(content, functionCode, basePile, deviceCode);
                break;
            case "06":
                content = "柴油发电机自启失败(尝试几次启动都未成功后触发)";
                log.info("【设备报警】"+content);
                alarmUpload(content,functionCode,basePile,deviceCode);
                break;
            case "07":
                content = "热风机状态异常";
                log.info("【设备报警】"+content);
                alarmUpload(content,functionCode,basePile,deviceCode);
                break;
        }
    }

    private void alarmUpload(String content, String functionCode, String basePile, String deviceCode) {

        AlarmRecord alarmRecord = new AlarmRecord();
        alarmRecord.setAlarmType(functionCode);
        alarmRecord.setAlarmContent(content);
        alarmRecord.setAlarmTime(new Date());
        alarmRecord.setPileId(pileService.selectPileByPileCode(deviceCode+"-"+basePile).getPileId());

        alarmRecordService.insertAlarmRecord(alarmRecord);
    }

    private String getDeviceCodeByIp(String ip) {
        String redisKey = "ip:device:" + ip;
        return redisTemplate.opsForValue().get(redisKey);
    }
}
