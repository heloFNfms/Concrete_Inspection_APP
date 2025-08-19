package com.ruoyi.device.mapper;

import java.time.LocalDateTime;
import java.util.List;
import com.ruoyi.device.domain.DeviceOil;
import org.apache.ibatis.annotations.*;

/**
 * 设备油量记录Mapper接口
 * 
 * @author ruoyi
 * @date 2024-06-25
 */
@Mapper
public interface DeviceOilMapper 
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
     * 删除设备油量记录
     * 
     * @param oilId 设备油量记录主键
     * @return 结果
     */
    public int deleteDeviceOilByOilId(Long oilId);

    /**
     * 批量删除设备油量记录
     * 
     * @param oilIds 需要删除的数据主键集合
     * @return 结果
     */
    public int deleteDeviceOilByOilIds(Long[] oilIds);
    
    /**
     * 通过设备ID删除设备油量记录
     * 
     * @param deviceId 设备ID
     * @return 结果
     */
    public int deleteDeviceOilByDeviceId(Long deviceId);
    
    /**
     * 批量删除设备油量记录
     * 
     * @param deviceIds 需要删除的设备ID集合
     * @return 结果
     */
    public int deleteDeviceOilByDeviceIds(Long[] deviceIds);


    // 插入（带分表逻辑）
    @InsertProvider(type = com.ruoyi.device.mapper.provider.DeviceOilSqlProvider.class, method = "insertWithSubTable")
    int insertWithSubTable(@Param("data") DeviceOil deviceOil);

    // 跨分表时间范围查询
    @SelectProvider(type = com.ruoyi.device.mapper.provider.DeviceOilSqlProvider.class, method = "selectByTimeRangeWithSubTable")
    @Results({
            @Result(property = "oilId", column = "oil_id"),
            @Result(property = "deviceId", column = "device_id"),
            @Result(property = "oilLevel", column = "oil_level"),
            @Result(property = "recordTime", column = "record_time"),
            @Result(property = "createBy", column = "create_by"),
            @Result(property = "createTime", column = "create_time"),
            @Result(property = "remark", column = "remark")
    })
    List<DeviceOil> selectByTimeRangeWithSubTable(@Param("start") LocalDateTime start,
                                                  @Param("end") LocalDateTime end);

    // 查询某张分表中某条记录
    @Select("SELECT * FROM device_oil_${yearMonth} WHERE oil_id = #{oilId}")
    @Results({
            @Result(property = "oilId", column = "oil_id"),
            @Result(property = "deviceId", column = "device_id"),
            @Result(property = "oilLevel", column = "oil_level"),
            @Result(property = "recordTime", column = "record_time"),
            @Result(property = "createBy", column = "create_by"),
            @Result(property = "createTime", column = "create_time"),
            @Result(property = "remark", column = "remark")
    })
    DeviceOil selectByYearMonthAndId(@Param("yearMonth") String yearMonth, @Param("oilId") Long oilId);

    // 更新
    int updateByYearMonth(@Param("data") DeviceOil deviceOil, @Param("yearMonth") String yearMonth);

    // 删除（单个 & 批量）
    int deleteByYearMonthAndId(@Param("yearMonth") String yearMonth, @Param("oilId") Long oilId);
    int deleteByYearMonthAndIds(@Param("yearMonth") String yearMonth, @Param("oilIds") Long[] oilIds);

    // 查询已有分表
    List<String> selectExistingSubTables();


    /**
     * 查询设备最新油量记录（从分表中）
     * @param deviceId 设备ID
     * @return 最新油量记录
     */
    DeviceOil selectLatestByDeviceIdAndYearMonth(@Param("deviceId") Long deviceId, @Param("yearMonth") String yearMonth);

} 