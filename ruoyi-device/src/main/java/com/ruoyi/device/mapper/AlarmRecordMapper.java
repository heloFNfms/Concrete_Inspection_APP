package com.ruoyi.device.mapper;

import java.util.List;
import com.ruoyi.device.domain.AlarmRecord;

/**
 * 报警记录Mapper接口
 * 
 * @author ruoyi
 * @date 2024-06-25
 */
public interface AlarmRecordMapper {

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
     * @return 报警记录集合
     */
    List<AlarmRecord> selectUnconfirmedAlarmRecordList(AlarmRecord alarmRecord);

    /**
     * 根据设备ID查询报警记录列表
     *
     * @param deviceId 设备ID（实际为 pileId）
     * @return 报警记录集合
     */
    List<AlarmRecord> selectAlarmRecordByDeviceId(Long deviceId);

    /**
     * 新增报警记录
     *
     * @param alarmRecord 报警记录
     * @return 结果
     */
    int insertAlarmRecord(AlarmRecord alarmRecord);

    /**
     * 修改报警记录
     *
     * @param alarmRecord 报警记录
     * @return 结果
     */
    int updateAlarmRecord(AlarmRecord alarmRecord);

    /**
     * 确认报警记录
     *
     * @param alarmRecord 报警记录（仅更新状态、确认人、时间）
     * @return 结果
     */
    int confirmAlarmRecord(AlarmRecord alarmRecord);


    int deleteAlarmRecordByAlarmId(Long alarmId);

    int deleteAlarmRecordByAlarmIds(Long[] alarmIds);
}