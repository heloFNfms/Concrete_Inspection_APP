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
 * 基桩室内环境记录对象 pile_indoor
 * 
 * @author ruoyi
 * @date 2024-06-25
 */
@ApiModel(value = "PileIndoor", description = "基桩室内环境记录对象")
public class PileIndoor extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 室内环境记录ID */
    @ApiModelProperty(value = "室内环境记录ID", example = "1")
    private Long indoorId;

    /** 基桩ID */
    @Excel(name = "基桩ID")
    @ApiModelProperty(value = "基桩ID", example = "1")
    private Long pileId;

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

    public void setIndoorId(Long indoorId) 
    {
        this.indoorId = indoorId;
    }

    public Long getIndoorId() 
    {
        return indoorId;
    }

    public void setPileId(Long pileId) 
    {
        this.pileId = pileId;
    }

    public Long getPileId() 
    {
        return pileId;
    }

    public void setIndoorTemp(BigDecimal indoorTemp) 
    {
        this.indoorTemp = indoorTemp;
    }

    public BigDecimal getIndoorTemp() 
    {
        return indoorTemp;
    }

    public void setIndoorHumidity(BigDecimal indoorHumidity) 
    {
        this.indoorHumidity = indoorHumidity;
    }

    public BigDecimal getIndoorHumidity() 
    {
        return indoorHumidity;
    }
    
    public void setCoLevel(BigDecimal coLevel) 
    {
        this.coLevel = coLevel;
    }

    public BigDecimal getCoLevel() 
    {
        return coLevel;
    }
    
    public void setRecordTime(Date recordTime) 
    {
        this.recordTime = recordTime;
    }

    public Date getRecordTime() 
    {
        return recordTime;
    }

    @Override
    public String toString() {
        return new ToStringBuilder(this,ToStringStyle.MULTI_LINE_STYLE)
            .append("indoorId", getIndoorId())
            .append("pileId", getPileId())
            .append("indoorTemp", getIndoorTemp())
            .append("indoorHumidity", getIndoorHumidity())
            .append("coLevel", getCoLevel())
            .append("recordTime", getRecordTime())
            .append("createBy", getCreateBy())
            .append("createTime", getCreateTime())
            .append("remark", getRemark())
            .toString();
    }
} 