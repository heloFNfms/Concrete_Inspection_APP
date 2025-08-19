package com.ruoyi.device.domain.req;

import lombok.Data;

@Data
public class DeviceSetup {
    // 设备SN
    private String deviceSn;
    // 符号+两位温度下限
    private Integer tempLow;
    // 符号+两位温度上限
    private Integer tempHigh;
    // CO浓度上限
    private Integer coLimit;
    // 两位大油箱油量下限百分比
    private Integer oilLow;
    // 两位上传频率(一天上传几次采集数据)
    private Integer uploadFrequency;
}