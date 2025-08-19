package com.ruoyi.device.service.impl;

import java.time.LocalDateTime;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.device.mapper.DeviceOilMapper;
import com.ruoyi.device.domain.DeviceOil;
import com.ruoyi.device.service.IDeviceOilService;

/**
 * 设备油量记录Service业务层处理
 * 
 * @author ruoyi
 * @date 2024-06-25
 */
@Service
public class DeviceOilServiceImpl implements IDeviceOilService 
{
    @Autowired
    private DeviceOilMapper deviceOilMapper;

    /**
     * 查询设备油量记录
     * 
     * @param oilId 设备油量记录主键
     * @return 设备油量记录
     */
    @Override
    public DeviceOil selectDeviceOilByOilId(Long oilId)
    {
        return deviceOilMapper.selectDeviceOilByOilId(oilId);
    }

    /**
     * 查询设备油量记录列表
     * 
     * @param deviceOil 设备油量记录
     * @return 设备油量记录
     */
    @Override
    public List<DeviceOil> selectDeviceOilList(DeviceOil deviceOil)
    {
        return deviceOilMapper.selectDeviceOilList(deviceOil);
    }
    
    /**
     * 查询设备最新油量记录
     * 
     * @param deviceId 设备ID
     * @return 设备油量记录
     */
    @Override
    public DeviceOil selectLatestDeviceOilByDeviceId(Long deviceId)
    {
        return deviceOilMapper.selectLatestDeviceOilByDeviceId(deviceId);
    }

    /**
     * 新增设备油量记录
     * 
     * @param deviceOil 设备油量记录
     * @return 结果
     */
    @Override
    public int insertDeviceOil(DeviceOil deviceOil)
    {
        return deviceOilMapper.insertDeviceOil(deviceOil);
    }

    /**
     * 修改设备油量记录
     * 
     * @param deviceOil 设备油量记录
     * @return 结果
     */
    @Override
    public int updateDeviceOil(DeviceOil deviceOil)
    {
        return deviceOilMapper.updateDeviceOil(deviceOil);
    }

    /**
     * 批量删除设备油量记录
     * 
     * @param oilIds 需要删除的设备油量记录主键
     * @return 结果
     */
    @Override
    public int deleteDeviceOilByOilIds(Long[] oilIds)
    {
        return deviceOilMapper.deleteDeviceOilByOilIds(oilIds);
    }

    /**
     * 删除设备油量记录信息
     * 
     * @param oilId 设备油量记录主键
     * @return 结果
     */
    @Override
    public int deleteDeviceOilByOilId(Long oilId)
    {
        return deviceOilMapper.deleteDeviceOilByOilId(oilId);
    }

    @Override
    public int insertDeviceOilWithSubTable(DeviceOil deviceOil) {
        return deviceOilMapper.insertWithSubTable(deviceOil);
    }

    @Override
    public List<DeviceOil> selectDeviceOilsByTimeRange(LocalDateTime start, LocalDateTime end) {
        return deviceOilMapper.selectByTimeRangeWithSubTable(start, end);
    }

    @Override
    public DeviceOil selectByYearMonthAndId(String yearMonth, Long oilId) {
        return deviceOilMapper.selectByYearMonthAndId(yearMonth, oilId);
    }

    @Override
    public int updateByYearMonth(DeviceOil deviceOil, String yearMonth) {
        return deviceOilMapper.updateByYearMonth(deviceOil, yearMonth);
    }

    @Override
    public int deleteByYearMonthAndId(String yearMonth, Long oilId) {
        return deviceOilMapper.deleteByYearMonthAndId(yearMonth, oilId);
    }

    @Override
    public int deleteByYearMonthAndIds(String currentYearMonth, Long[] oilIds) {
        return deviceOilMapper.deleteDeviceOilByOilIds(oilIds);
    }

    @Override
    public List<String> getExistingSubTables() {
        return deviceOilMapper.selectExistingSubTables();
    }

    @Override
    public DeviceOil selectLatestByDeviceIdAndYearMonth(Long deviceId, String currentYearMonth) {
        return deviceOilMapper.selectLatestByDeviceIdAndYearMonth(deviceId, currentYearMonth);
    }
} 