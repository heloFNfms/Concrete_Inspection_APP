package com.ruoyi.device.domain;

import java.util.Date;
import com.fasterxml.jackson.annotation.JsonFormat;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;

/**
 * 传感器数据对象 sensor_data
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@ApiModel(value = "SensorData", description = "传感器数据对象")
public class SensorData extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 数据ID */
    @ApiModelProperty(value = "数据ID", example = "1")
    private Long dataId;

    /** 点位ID */
    @Excel(name = "点位ID")
    @ApiModelProperty(value = "点位ID", example = "1")
    private Long pointId;

    /** 温度值(℃) */
    @Excel(name = "温度值(℃)")
    @ApiModelProperty(value = "温度值(℃)", example = "25.5")
    private Double temperature;

    /** 湿度值(%) */
    @Excel(name = "湿度值(%)")
    @ApiModelProperty(value = "湿度值(%)", example = "65.2")
    private Double humidity;

    /** 传感器电量(%) */
    @Excel(name = "传感器电量(%)")
    @ApiModelProperty(value = "传感器电量(%)", example = "95.0")
    private Double batteryLevel;

    /** 采集时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "采集时间", width = 30, dateFormat = "yyyy-MM-dd HH:mm:ss")
    @ApiModelProperty(value = "采集时间", example = "2024-06-24 12:00:00")
    private Date collectTime;
    
    public void setDataId(Long dataId) 
    {
        this.dataId = dataId;
    }

    public Long getDataId() 
    {
        return dataId;
    }

    public void setPointId(Long pointId) 
    {
        this.pointId = pointId;
    }

    public Long getPointId() 
    {
        return pointId;
    }

    public void setTemperature(Double temperature) 
    {
        this.temperature = temperature;
    }

    public Double getTemperature() 
    {
        return temperature;
    }

    public void setHumidity(Double humidity) 
    {
        this.humidity = humidity;
    }

    public Double getHumidity() 
    {
        return humidity;
    }

    public void setBatteryLevel(Double batteryLevel) 
    {
        this.batteryLevel = batteryLevel;
    }

    public Double getBatteryLevel() 
    {
        return batteryLevel;
    }

    public void setCollectTime(Date collectTime) 
    {
        this.collectTime = collectTime;
    }

    public Date getCollectTime() 
    {
        return collectTime;
    }

    @Override
    public String toString() {
        return new ToStringBuilder(this, ToStringStyle.MULTI_LINE_STYLE)
            .append("dataId", getDataId())
            .append("pointId", getPointId())
            .append("temperature", getTemperature())
            .append("humidity", getHumidity())
            .append("batteryLevel", getBatteryLevel())
            .append("collectTime", getCollectTime())
            .append("createBy", getCreateBy())
            .append("createTime", getCreateTime())
            .append("updateBy", getUpdateBy())
            .append("updateTime", getUpdateTime())
            .append("remark", getRemark())
            .toString();
    }
} 