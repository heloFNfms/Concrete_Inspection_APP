package com.ruoyi.device.domain;

import java.math.BigDecimal;

import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;

/**
 * 设备信息对象 device
 *
 * @author ruoyi
 * @date 2024-06-24
 */
@ApiModel(value = "Device", description = "设备信息对象")
public class Device extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 设备ID */
    @ApiModelProperty(value = "设备ID", example = "1")
    private Long deviceId;

    /** 所属分组ID */
    @Excel(name = "所属分组ID")
    @ApiModelProperty(value = "所属分组ID", example = "1")
    private Long groupId;

    /** 设备编号 */
    @Excel(name = "设备编号")
    @ApiModelProperty(value = "设备编号", example = "DEVICE001")
    private String deviceCode;

    /** 设备名称 */
    @Excel(name = "设备名称")
    @ApiModelProperty(value = "设备名称", example = "桩基设备A")
    private String deviceName;



    /** 所属分组名称 */
    @Excel(name = "所属分组")
    @ApiModelProperty(value = "所属分组名称", example = "桩基组")
    private String groupName;

    /** 最新油箱油量(%) */
    @Excel(name = "油箱油量(%)")
    @ApiModelProperty(value = "油箱油量(%)", example = "85.5")
    private BigDecimal oilLevel;

    /** 设备状态 */
    @Excel(name = "设备状态")
    @ApiModelProperty(value = "设备状态", example = "1")
    private Integer status;

    // ---------------- Getter / Setter ----------------

    public Long getDeviceId() {
        return deviceId;
    }

    public void setDeviceId(Long deviceId) {
        this.deviceId = deviceId;
    }

    public Long getGroupId() {
        return groupId;
    }

    public void setGroupId(Long groupId) {
        this.groupId = groupId;
    }

    public String getDeviceCode() {
        return deviceCode;
    }

    public void setDeviceCode(String deviceCode) {
        this.deviceCode = deviceCode;
    }

    public String getDeviceName()
    {
        return deviceName;
    }

    public void setDeviceName(String deviceName)
    {
        this.deviceName = deviceName;
    }



    public String getGroupName() {
        return groupName;
    }

    public void setGroupName(String groupName) {
        this.groupName = groupName;
    }

    public BigDecimal getOilLevel() {
        return oilLevel;
    }

    public void setOilLevel(BigDecimal oilLevel) {
        this.oilLevel = oilLevel;
    }

    public Integer getStatus() {
        return status;
    }

    public void setStatus(Integer status) {
        this.status = status;
    }

    // ---------------- ToString ----------------

    @Override
    public String toString() {
        return new ToStringBuilder(this, ToStringStyle.MULTI_LINE_STYLE)
                .append("deviceId", getDeviceId())
                .append("groupId", getGroupId())
                .append("deviceCode", getDeviceCode())
                .append("deviceName", getDeviceName())
                
                .append("groupName", getGroupName())
                .append("oilLevel", getOilLevel())
                .append("status", getStatus())
                .append("createBy", getCreateBy())
                .append("createTime", getCreateTime())
                .append("updateBy", getUpdateBy())
                .append("updateTime", getUpdateTime())
                .append("remark", getRemark())
                .toString();
    }
}
