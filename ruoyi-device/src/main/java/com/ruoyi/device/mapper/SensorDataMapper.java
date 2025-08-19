package com.ruoyi.device.mapper;

import java.util.List;
import com.ruoyi.device.domain.SensorData;
import org.apache.ibatis.annotations.Param;

/**
 * 传感器数据Mapper接口
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
public interface SensorDataMapper 
{
    /**
     * 查询传感器数据
     * 
     * @param dataId 传感器数据主键
     * @return 传感器数据
     */
    public SensorData selectSensorDataByDataId(Long dataId);

    /**
     * 查询传感器数据列表
     * 
     * @param sensorData 传感器数据
     * @return 传感器数据集合
     */
    public List<SensorData> selectSensorDataList(SensorData sensorData);

    /**
     * 根据基桩ID和orderNum查询传感器数据列表
     * 
     * @param pileId 基桩ID
     * @param orderNum 插入顺序
     * @return 传感器数据集合
     */
    public List<SensorData> selectSensorDataListByPileIdAndOrderNum(@Param("pileId") Long pileId, @Param("orderNum") Integer orderNum);

    /**
     * 新增传感器数据
     * 
     * @param sensorData 传感器数据
     * @return 结果
     */
    public int insertSensorData(SensorData sensorData);

    /**
     * 修改传感器数据
     * 
     * @param sensorData 传感器数据
     * @return 结果
     */
    public int updateSensorData(SensorData sensorData);

    /**
     * 删除传感器数据
     * 
     * @param dataId 传感器数据主键
     * @return 结果
     */
    public int deleteSensorDataByDataId(Long dataId);

    /**
     * 批量删除传感器数据
     * 
     * @param dataIds 需要删除的数据主键集合
     * @return 结果
     */
    public int deleteSensorDataByDataIds(Long[] dataIds);
    
    /**
     * 通过点位ID删除传感器数据
     * 
     * @param pointId 点位ID
     * @return 结果
     */
    public int deleteSensorDataByPointId(Long pointId);
    
    /**
     * 批量删除传感器数据
     * 
     * @param pointIds 需要删除的点位ID集合
     * @return 结果
     */
    public int deleteSensorDataByPointIds(Long[] pointIds);

    /**
     * 根据点位ID获取最新的传感器数据
     * 
     * @param pointId 点位ID
     * @return 传感器数据
     */
    public SensorData selectLatestSensorDataByPointId(Long pointId);
} 