package com.ruoyi.device.service;

import java.util.List;
import com.ruoyi.device.domain.AlarmRecord;

/**
 * 报警记录Service接口
 * 
 * @author ruoyi
 * @date 2024-06-25
 */
public interface IAlarmRecordService {

    /**
     * 查询报警记录
     *
     * @param alarmId 报警记录主键
     * @return 报警记录
     */
    AlarmRecord selectAlarmRecordByAlarmId(Long alarmId);

    /**
     * 查询报警记录列表
     *
     * @param alarmRecord 查询条件
     * @return 报警记录集合
     */
    List<AlarmRecord> selectAlarmRecordList(AlarmRecord alarmRecord);

    /**
     * 查询未确认的报警记录列表
     *
     * @param alarmRecord 查询条件
     * @return 未确认报警记录集合
     */
    List<AlarmRecord> selectUnconfirmedAlarmRecordList(AlarmRecord alarmRecord);

    /**
     * 根据设备ID查询报警记录列表
     *
     * @param deviceId 设备ID
     * @return 报警记录集合
     */
    List<AlarmRecord> selectAlarmRecordByDeviceId(Long deviceId);

    /**
     * 插入报警记录
     *
     * @param alarmRecord 报警记录
     * @return 插入结果
     */
    int insertAlarmRecord(AlarmRecord alarmRecord);

    /**
     * 更新报警记录
     *
     * @param alarmRecord 报警记录
     * @return 更新结果
     */
    int updateAlarmRecord(AlarmRecord alarmRecord);

    /**
     * 确认报警（更新状态为已确认）
     *
     * @param alarmRecord 包含确认人和时间
     * @return 处理结果
     */
    int confirmAlarmRecord(AlarmRecord alarmRecord);


    /**
     * 批量删除报警记录
     *
     * @param alarmIds 需要删除的主键数组
     * @return 结果
     */
    public int deleteAlarmRecordByAlarmIds(Long[] alarmIds) ;

    /**
     * 删除单条报警记录
     *
     * @param alarmId 报警记录主键
     * @return 结果
     */
    public int deleteAlarmRecordByAlarmId(Long alarmId) ;
}