package com.ruoyi.device.domain;

import java.math.BigDecimal;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;

/**
 * 基桩信息对象 pile
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@ApiModel(value = "Pile", description = "基桩信息对象")
public class Pile extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 基桩ID */
    @ApiModelProperty(value = "基桩ID", example = "1")
    private Long pileId;

    /** 设备ID */
    @Excel(name = "设备ID")
    @ApiModelProperty(value = "设备ID", example = "1")
    private Long deviceId;

    /** 纬度 */
    @Excel(name = "纬度")
    @ApiModelProperty(value = "纬度", example = "39.9042")
    private BigDecimal latitude;

    /** 经度 */
    @Excel(name = "经度")
    @ApiModelProperty(value = "经度", example = "116.4074")
    private BigDecimal longitude;

    /** 基桩名称 */
    @Excel(name = "基桩名称")
    @ApiModelProperty(value = "基桩名称", example = "基桩A")
    private String pileName;

    /** 设备名称 */
    @Excel(name = "设备名称")
    @ApiModelProperty(value = "设备名称", example = "桩基设备A")
    private String deviceName;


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


    @Excel(name="基桩编码")
    @ApiModelProperty(value = "基桩编码", example = "P01")
    private String pileCode;

    public String getPileCode() {
        return pileCode;
    }

    public void setPileCode(String pileCode) {
        this.pileCode = pileCode;
    }

    public String getPileName() {
        return pileName;
    }

    public void setPileName(String pileName) {
        this.pileName = pileName;
    }

    public void setPileId(Long pileId) 
    {
        this.pileId = pileId;
    }

    public Long getPileId() 
    {
        return pileId;
    }

    public void setDeviceId(Long deviceId) 
    {
        this.deviceId = deviceId;
    }

    public Long getDeviceId() 
    {
        return deviceId;
    }

    public void setLatitude(BigDecimal latitude) 
    {
        this.latitude = latitude;
    }

    public BigDecimal getLatitude() 
    {
        return latitude;
    }

    public void setLongitude(BigDecimal longitude) 
    {
        this.longitude = longitude;
    }

    public BigDecimal getLongitude() 
    {
        return longitude;
    }

    public String getDeviceName() 
    {
        return deviceName;
    }

    public void setDeviceName(String deviceName) 
    {
        this.deviceName = deviceName;
    }


    public BigDecimal getIndoorTemp() 
    {
        return indoorTemp;
    }

    public void setIndoorTemp(BigDecimal indoorTemp) 
    {
        this.indoorTemp = indoorTemp;
    }
    
    public BigDecimal getIndoorHumidity() 
    {
        return indoorHumidity;
    }

    public void setIndoorHumidity(BigDecimal indoorHumidity) 
    {
        this.indoorHumidity = indoorHumidity;
    }
    
    public BigDecimal getCoLevel() 
    {
        return coLevel;
    }

    public void setCoLevel(BigDecimal coLevel) 
    {
        this.coLevel = coLevel;
    }

    @Override
    public String toString() {
        return new ToStringBuilder(this, ToStringStyle.MULTI_LINE_STYLE)
            .append("pileId", getPileId())
            .append("deviceId", getDeviceId())
            .append("latitude", getLatitude())
            .append("longitude", getLongitude())
            .append("pileName", getPileName())
            .append("indoorTemp", getIndoorTemp())
            .append("indoorHumidity", getIndoorHumidity())
            .append("coLevel", getCoLevel())
            .append("createBy", getCreateBy())
            .append("createTime", getCreateTime())
            .append("updateBy", getUpdateBy())
            .append("updateTime", getUpdateTime())
            .append("remark", getRemark())
            .toString();
    }
}