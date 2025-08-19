package com.ruoyi.device.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.device.mapper.SensorDataMapper;
import com.ruoyi.device.domain.SensorData;
import com.ruoyi.device.service.ISensorDataService;

/**
 * 传感器数据Service业务层处理
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@Service
public class SensorDataServiceImpl implements ISensorDataService 
{
    @Autowired
    private SensorDataMapper sensorDataMapper;

    /**
     * 查询传感器数据
     * 
     * @param dataId 传感器数据主键
     * @return 传感器数据
     */
    @Override
    public SensorData selectSensorDataByDataId(Long dataId)
    {
        return sensorDataMapper.selectSensorDataByDataId(dataId);
    }

    /**
     * 查询传感器数据列表
     * 
     * @param sensorData 传感器数据
     * @return 传感器数据
     */
    @Override
    public List<SensorData> selectSensorDataList(SensorData sensorData)
    {
        return sensorDataMapper.selectSensorDataList(sensorData);
    }

    /**
     * 根据基桩ID和orderNum查询传感器数据列表
     * 
     * @param pileId 基桩ID
     * @param orderNum 插入顺序
     * @return 传感器数据集合
     */
    @Override
    public List<SensorData> selectSensorDataListByPileIdAndOrderNum(Long pileId, Integer orderNum)
    {
        return sensorDataMapper.selectSensorDataListByPileIdAndOrderNum(pileId, orderNum);
    }

    /**
     * 新增传感器数据
     * 
     * @param sensorData 传感器数据
     * @return 结果
     */
    @Override
    public int insertSensorData(SensorData sensorData)
    {
        return sensorDataMapper.insertSensorData(sensorData);
    }

    /**
     * 修改传感器数据
     * 
     * @param sensorData 传感器数据
     * @return 结果
     */
    @Override
    public int updateSensorData(SensorData sensorData)
    {
        return sensorDataMapper.updateSensorData(sensorData);
    }

    /**
     * 批量删除传感器数据
     * 
     * @param dataIds 需要删除的传感器数据主键
     * @return 结果
     */
    @Override
    public int deleteSensorDataByDataIds(Long[] dataIds)
    {
        return sensorDataMapper.deleteSensorDataByDataIds(dataIds);
    }

    /**
     * 删除传感器数据信息
     * 
     * @param dataId 传感器数据主键
     * @return 结果
     */
    @Override
    public int deleteSensorDataByDataId(Long dataId)
    {
        return sensorDataMapper.deleteSensorDataByDataId(dataId);
    }

    /**
     * 根据点位ID获取最新的传感器数据
     * 
     * @param pointId 点位ID
     * @return 传感器数据
     */
    @Override
    public SensorData selectLatestSensorDataByPointId(Long pointId)
    {
        return sensorDataMapper.selectLatestSensorDataByPointId(pointId);
    }
} 