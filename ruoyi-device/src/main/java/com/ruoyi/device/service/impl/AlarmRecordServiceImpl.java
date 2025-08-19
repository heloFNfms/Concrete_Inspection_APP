package com.ruoyi.device.service.impl;

import java.util.Date;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.device.mapper.AlarmRecordMapper;
import com.ruoyi.device.domain.AlarmRecord;
import com.ruoyi.device.service.IAlarmRecordService;
import com.ruoyi.common.utils.SecurityUtils;

/**
 * 报警记录Service业务层处理
 * 
 * @author ruoyi
 * @date 2024-06-25
 */
@Service
public class AlarmRecordServiceImpl implements IAlarmRecordService {

    @Autowired
    private AlarmRecordMapper alarmRecordMapper;

    /**
     * 查询报警记录
     *
     * @param alarmId 报警记录主键
     * @return 报警记录
     */
    @Override
    public AlarmRecord selectAlarmRecordByAlarmId(Long alarmId) {
        return alarmRecordMapper.selectAlarmRecordByAlarmId(alarmId);
    }

    /**
     * 查询报警记录列表
     *
     * @param alarmRecord 报警记录
     * @return 报警记录列表
     */
    @Override
    public List<AlarmRecord> selectAlarmRecordList(AlarmRecord alarmRecord) {
        return alarmRecordMapper.selectAlarmRecordList(alarmRecord);
    }

    /**
     * 查询未确认的报警记录列表
     *
     * @param alarmRecord 报警记录
     * @return 未确认报警记录列表
     */
    @Override
    public List<AlarmRecord> selectUnconfirmedAlarmRecordList(AlarmRecord alarmRecord) {
        alarmRecord.setStatus("0"); // 0 表示未确认
        return alarmRecordMapper.selectAlarmRecordList(alarmRecord);
    }

    /**
     * 根据设备ID查询报警记录
     *
     * @param deviceId 设备ID
     * @return 报警记录列表
     */
    @Override
    public List<AlarmRecord> selectAlarmRecordByDeviceId(Long deviceId) {
        return alarmRecordMapper.selectAlarmRecordByDeviceId(deviceId);
    }

    /**
     * 新增报警记录
     *
     * @param alarmRecord 报警记录
     * @return 结果
     */
    @Override
    public int insertAlarmRecord(AlarmRecord alarmRecord) {
        if (alarmRecord.getAlarmTime() == null) {
            alarmRecord.setAlarmTime(new Date());
        }
        alarmRecord.setStatus("0"); // 新增报警默认未确认
        return alarmRecordMapper.insertAlarmRecord(alarmRecord);
    }

    /**
     * 修改报警记录
     *
     * @param alarmRecord 报警记录
     * @return 结果
     */
    @Override
    public int updateAlarmRecord(AlarmRecord alarmRecord) {
        return alarmRecordMapper.updateAlarmRecord(alarmRecord);
    }

    /**
     * 确认报警
     *
     * @param alarmRecord 报警记录
     * @return 结果
     */
    @Override
    public int confirmAlarmRecord(AlarmRecord alarmRecord) {
        alarmRecord.setStatus("1"); // 1 表示已确认
        alarmRecord.setConfirmTime(new Date());
        alarmRecord.setConfirmBy(SecurityUtils.getUsername());
        return alarmRecordMapper.confirmAlarmRecord(alarmRecord);
    }

    /**
     * 批量删除报警记录
     *
     * @param alarmIds 需要删除的主键数组
     * @return 结果
     */
    @Override
    public int deleteAlarmRecordByAlarmIds(Long[] alarmIds) {
        return alarmRecordMapper.deleteAlarmRecordByAlarmIds(alarmIds);
    }

    /**
     * 删除单条报警记录
     *
     * @param alarmId 报警记录主键
     * @return 结果
     */
    @Override
    public int deleteAlarmRecordByAlarmId(Long alarmId) {
        return alarmRecordMapper.deleteAlarmRecordByAlarmId(alarmId);
    }

}