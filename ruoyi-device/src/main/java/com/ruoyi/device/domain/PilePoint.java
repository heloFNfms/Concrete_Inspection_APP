package com.ruoyi.device.domain;

import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import com.fasterxml.jackson.annotation.JsonFormat;

import java.math.BigDecimal;
import java.util.Date;

/**
 * 点位信息对象 pile_point
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@ApiModel(value = "PilePoint", description = "点位信息对象")
public class PilePoint extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 点位ID */
    @ApiModelProperty(value = "点位ID", example = "1")
    private Long pointId;

    /** 基桩ID */
    @Excel(name = "基桩ID")
    @ApiModelProperty(value = "基桩ID", example = "1")
    private Long pileId;

    /** 插入顺序 */
    @Excel(name = "插入顺序")
    @ApiModelProperty(value = "插入顺序", example = "1")
    private Integer orderNum;

    /** 混凝土温度(℃) */
    @Excel(name = "混凝土温度(℃)")
    @ApiModelProperty(value = "混凝土温度(℃)", example = "25.5")
    private Double concreteTemp;

    /** 传感器电量(%) */
    @Excel(name = "传感器电量(%)")
    @ApiModelProperty(value = "传感器电量(%)", example = "95.0")
    private Double batteryLevel;

    /** 状态（0正常 1异常） */
    @Excel(name = "状态", readConverterExp = "0=正常,1=异常")
    @ApiModelProperty(value = "状态", example = "0", notes = "0=正常,1=异常")
    private String status;
    
    /** 室内温度(℃) */
    @Excel(name = "室内温度(℃)")
    @ApiModelProperty(value = "室内温度(℃)", example = "25.5")
    private BigDecimal indoorTemp;

    /** 室内湿度(%) */
    @Excel(name = "室内湿度(%)")
    @ApiModelProperty(value = "室内湿度(%)", example = "65.0")
    private BigDecimal indoorHumidity;
    
    /** CO浓度(ppm) */
    @Excel(name = "CO浓度(ppm)")
    @ApiModelProperty(value = "CO浓度(ppm)", example = "0.5")
    private BigDecimal coLevel;
    
    /** 记录时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "记录时间", width = 30, dateFormat = "yyyy-MM-dd HH:mm:ss")
    @ApiModelProperty(value = "记录时间", example = "2024-06-25 12:00:00")
    private Date recordTime;

    public void setPointId(Long pointId) 
    {
        this.pointId = pointId;
    }

    public Long getPointId() 
    {
        return pointId;
    }

    public void setPileId(Long pileId) 
    {
        this.pileId = pileId;
    }

    public Long getPileId() 
    {
        return pileId;
    }

    public void setOrderNum(Integer orderNum) 
    {
        this.orderNum = orderNum;
    }

    public Integer getOrderNum() 
    {
        return orderNum;
    }

    public void setConcreteTemp(Double concreteTemp) 
    {
        this.concreteTemp = concreteTemp;
    }

    public Double getConcreteTemp() 
    {
        return concreteTemp;
    }

    public void setBatteryLevel(Double batteryLevel) 
    {
        this.batteryLevel = batteryLevel;
    }

    public Double getBatteryLevel() 
    {
        return batteryLevel;
    }

    public void setStatus(String status) 
    {
        this.status = status;
    }

    public String getStatus() 
    {
        return status;
    }

    public BigDecimal getIndoorTemp() {
        return indoorTemp;
    }

    public void setIndoorTemp(BigDecimal indoorTemp) {
        this.indoorTemp = indoorTemp;
    }

    public BigDecimal getIndoorHumidity() {
        return indoorHumidity;
    }

    public void setIndoorHumidity(BigDecimal indoorHumidity) {
        this.indoorHumidity = indoorHumidity;
    }

    public BigDecimal getCoLevel() {
        return coLevel;
    }

    public void setCoLevel(BigDecimal coLevel) {
        this.coLevel = coLevel;
    }

    public Date getRecordTime() {
        return recordTime;
    }

    public void setRecordTime(Date recordTime) {
        this.recordTime = recordTime;
    }

    @Override
    public String toString() {
        return new ToStringBuilder(this, ToStringStyle.MULTI_LINE_STYLE)
            .append("pointId", getPointId())
            .append("pileId", getPileId())
            .append("orderNum", getOrderNum())
            .append("concreteTemp", getConcreteTemp())
            .append("batteryLevel", getBatteryLevel())
            .append("status", getStatus())
            .append("indoorTemp", getIndoorTemp())
            .append("indoorHumidity", getIndoorHumidity())
            .append("coLevel", getCoLevel())
            .append("recordTime", getRecordTime())
            .append("createBy", getCreateBy())
            .append("createTime", getCreateTime())
            .append("updateBy", getUpdateBy())
            .append("updateTime", getUpdateTime())
            .append("remark", getRemark())
            .toString();
    }
} 