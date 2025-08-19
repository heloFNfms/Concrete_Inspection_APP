package com.ruoyi.device.domain;

import java.math.BigDecimal;
import java.util.Date;

import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;

/**
 * 设备油量记录对象 device_oil
 * 
 * @author ruoyi
 * @date 2024-06-25
 */
@ApiModel(value = "DeviceOil", description = "设备油量记录对象")
public class DeviceOil extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 油量记录ID */
    @ApiModelProperty(value = "油量记录ID", example = "1")
    private Long oilId;

    /** 设备ID */
    @Excel(name = "设备ID")
    @ApiModelProperty(value = "设备ID", example = "1")
    private Long deviceId;

    /** 油箱油量(%) */
    @Excel(name = "油箱油量(%)")
    @ApiModelProperty(value = "油箱油量(%)", example = "85.5")
    private BigDecimal oilLevel;
    
    /** 记录时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "记录时间", width = 30, dateFormat = "yyyy-MM-dd HH:mm:ss")
    @ApiModelProperty(value = "记录时间", example = "2024-06-25 12:00:00")
    private Date recordTime;

    /** 设备名称 */
    @Excel(name = "设备名称")
    @ApiModelProperty(value = "设备名称", example = "挖掘机-001")
    private String deviceName;

    public void setOilId(Long oilId) 
    {
        this.oilId = oilId;
    }

    public Long getOilId() 
    {
        return oilId;
    }

    public void setDeviceId(Long deviceId) 
    {
        this.deviceId = deviceId;
    }

    public Long getDeviceId() 
    {
        return deviceId;
    }

    public void setOilLevel(BigDecimal oilLevel) 
    {
        this.oilLevel = oilLevel;
    }

    public BigDecimal getOilLevel() 
    {
        return oilLevel;
    }
    
    public void setRecordTime(Date recordTime) 
    {
        this.recordTime = recordTime;
    }

    public Date getRecordTime() 
    {
        return recordTime;
    }

    public void setDeviceName(String deviceName) 
    {
        this.deviceName = deviceName;
    }

    public String getDeviceName() 
    {
        return deviceName;
    }

    @Override
    public String toString() {
        return new ToStringBuilder(this,ToStringStyle.MULTI_LINE_STYLE)
            .append("oilId", getOilId())
            .append("deviceId", getDeviceId())
            .append("oilLevel", getOilLevel())
            .append("recordTime", getRecordTime())
            .append("createBy", getCreateBy())
            .append("createTime", getCreateTime())
            .append("remark", getRemark())
            .append("deviceName", getDeviceName())
            .toString();
    }
} 