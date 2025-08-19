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
 * 报警记录对象 alarm_record
 * 
 * @author ruoyi
 * @date 2024-06-25
 */
@ApiModel(value = "AlarmRecord", description = "报警记录对象")
public class AlarmRecord extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 报警ID */
    @ApiModelProperty(value = "报警ID", example = "1")
    private Long alarmId;

    /** 报警类型功能码 */
    @Excel(name = "报警类型", readConverterExp = "功能码")
    @ApiModelProperty(value = "功能码", example = "0")
    private String alarmType;

    /** 报警内容 */
    @Excel(name = "报警内容")
    @ApiModelProperty(value = "报警内容", example = "设备油量不足")
    private String alarmContent;

    /** 基桩ID */
    @Excel(name = "基桩ID")
    @ApiModelProperty(value = "基桩ID", example = "1")
    private Long pileId;

    /** 报警时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "报警时间", width = 30, dateFormat = "yyyy-MM-dd HH:mm:ss")
    @ApiModelProperty(value = "报警时间", example = "2024-06-25 12:00:00")
    private Date alarmTime;

    /** 报警状态（0未确认 1已确认） */
    @Excel(name = "报警状态", readConverterExp = "0=未确认,1=已确认")
    @ApiModelProperty(value = "报警状态（0未确认 1已确认）", example = "0")
    private String status;

    /** 确认时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "确认时间", width = 30, dateFormat = "yyyy-MM-dd HH:mm:ss")
    @ApiModelProperty(value = "确认时间", example = "2024-06-25 12:30:00")
    private Date confirmTime;

    /** 确认人 */
    @Excel(name = "确认人")
    @ApiModelProperty(value = "确认人", example = "admin")
    private String confirmBy;

    public void setAlarmId(Long alarmId) 
    {
        this.alarmId = alarmId;
    }

    public Long getAlarmId() 
    {
        return alarmId;
    }

    public void setAlarmType(String alarmType) 
    {
        this.alarmType = alarmType;
    }

    public String getAlarmType() 
    {
        return alarmType;
    }


    public void setAlarmContent(String alarmContent) 
    {
        this.alarmContent = alarmContent;
    }

    public String getAlarmContent() 
    {
        return alarmContent;
    }

    public void setPileId(Long pileId)
    {
        this.pileId = pileId;
    }

    public Long getPileId()
    {
        return pileId;
    }

    public void setAlarmTime(Date alarmTime) 
    {
        this.alarmTime = alarmTime;
    }

    public Date getAlarmTime() 
    {
        return alarmTime;
    }

    public void setStatus(String status) 
    {
        this.status = status;
    }

    public String getStatus() 
    {
        return status;
    }

    public void setConfirmTime(Date confirmTime) 
    {
        this.confirmTime = confirmTime;
    }

    public Date getConfirmTime() 
    {
        return confirmTime;
    }

    public void setConfirmBy(String confirmBy) 
    {
        this.confirmBy = confirmBy;
    }

    public String getConfirmBy() 
    {
        return confirmBy;
    }
    


    @Override
    public String toString() {
        return new ToStringBuilder(this, ToStringStyle.MULTI_LINE_STYLE)
            .append("alarmId", getAlarmId())
            .append("alarmType", getAlarmType())
            .append("alarmContent", getAlarmContent())
            .append("alarmTime", getAlarmTime())
            .append("status", getStatus())
            .append("confirmTime", getConfirmTime())
            .append("confirmBy", getConfirmBy())
            .append("createBy", getCreateBy())
            .append("createTime", getCreateTime())
            .append("updateBy", getUpdateBy())
            .append("updateTime", getUpdateTime())
            .append("remark", getRemark())
            .toString();
    }
} 