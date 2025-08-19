package com.ruoyi.device.service;

import java.time.LocalDateTime;
import java.util.List;
import com.ruoyi.device.domain.DeviceOil;

/**
 * 设备油量记录Service接口
 * 
 * @author ruoyi
 * @date 2024-06-25
 */
public interface IDeviceOilService 
{
    /**
     * 查询设备油量记录
     * 
     * @param oilId 设备油量记录主键
     * @return 设备油量记录
     */
    public DeviceOil selectDeviceOilByOilId(Long oilId);

    /**
     * 查询设备油量记录列表
     * 
     * @param deviceOil 设备油量记录
     * @return 设备油量记录集合
     */
    public List<DeviceOil> selectDeviceOilList(DeviceOil deviceOil);
    
    /**
     * 查询设备最新油量记录
     * 
     * @param deviceId 设备ID
     * @return 设备油量记录
     */
    public DeviceOil selectLatestDeviceOilByDeviceId(Long deviceId);

    /**
     * 新增设备油量记录
     * 
     * @param deviceOil 设备油量记录
     * @return 结果
     */
    public int insertDeviceOil(DeviceOil deviceOil);

    /**
     * 修改设备油量记录
     * 
     * @param deviceOil 设备油量记录
     * @return 结果
     */
    public int updateDeviceOil(DeviceOil deviceOil);

    /**
     * 批量删除设备油量记录
     * 
     * @param oilIds 需要删除的设备油量记录主键集合
     * @return 结果
     */
    public int deleteDeviceOilByOilIds(Long[] oilIds);

    /**
     * 删除设备油量记录信息
     * 
     * @param oilId 设备油量记录主键
     * @return 结果
     */
    public int deleteDeviceOilByOilId(Long oilId);

    /**
     * 根据分表策略插入点位信息
     *
     * @param deviceOil 点位信息
     * @return 插入结果
     */
    int insertDeviceOilWithSubTable(DeviceOil deviceOil);

    /**
     * 根据时间范围查询子表数据
     *
     * @param start 起始时间
     * @param end 截止时间
     * @return 点位信息集合
     */
    List<DeviceOil> selectDeviceOilsByTimeRange(LocalDateTime start, LocalDateTime end);


    /**
     * 根据年月和点位ID查询点位信息
     *
     * @param yearMonth 年月，格式yyyyMM
     * @param oilId 点位ID
     * @return 点位信息
     */
    DeviceOil selectByYearMonthAndId(String yearMonth, Long oilId);



    /**
     * 根据年月更新点位信息
     *
     * @param deviceOil 点位信息
     * @param yearMonth 年月，格式yyyyMM
     * @return 更新结果
     */
    int updateByYearMonth(DeviceOil deviceOil, String yearMonth);

    int deleteByYearMonthAndId(String yearMonth, Long oilId);

    int deleteByYearMonthAndIds(String currentYearMonth, Long[] oilIds);

    List<String> getExistingSubTables();

    DeviceOil selectLatestByDeviceIdAndYearMonth(Long deviceId, String currentYearMonth);
} 