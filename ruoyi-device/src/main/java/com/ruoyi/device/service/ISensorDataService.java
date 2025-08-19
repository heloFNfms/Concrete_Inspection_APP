package com.ruoyi.device.service;

import java.util.List;
import com.ruoyi.device.domain.SensorData;

/**
 * 传感器数据Service接口
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
public interface ISensorDataService 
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
    public List<SensorData> selectSensorDataListByPileIdAndOrderNum(Long pileId, Integer orderNum);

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
     * 批量删除传感器数据
     * 
     * @param dataIds 需要删除的传感器数据主键集合
     * @return 结果
     */
    public int deleteSensorDataByDataIds(Long[] dataIds);

    /**
     * 删除传感器数据信息
     * 
     * @param dataId 传感器数据主键
     * @return 结果
     */
    public int deleteSensorDataByDataId(Long dataId);

    /**
     * 根据点位ID获取最新的传感器数据
     * 
     * @param pointId 点位ID
     * @return 传感器数据
     */
    public SensorData selectLatestSensorDataByPointId(Long pointId);
} 