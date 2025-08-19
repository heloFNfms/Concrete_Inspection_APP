package com.ruoyi.device.service.impl;

import java.time.LocalDateTime;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.device.mapper.PilePointMapper;
import com.ruoyi.device.mapper.SensorDataMapper;
import com.ruoyi.device.domain.PilePoint;
import com.ruoyi.device.service.IPilePointService;

/**
 * 点位信息Service业务层处理
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@Service
public class PilePointServiceImpl implements IPilePointService 
{
    @Autowired
    private PilePointMapper pilePointMapper;


    /**
     * 查询点位信息
     * 
     * @param pointId 点位信息主键
     * @return 点位信息
     */
    @Override
    public PilePoint selectPilePointByPointId(Long pointId)
    {
        return pilePointMapper.selectPilePointByPointId(pointId);
    }

    /**
     * 查询点位信息列表
     * 
     * @param pilePoint 点位信息
     * @return 点位信息
     */
    @Override
    public List<PilePoint> selectPilePointList(PilePoint pilePoint)
    {
        return pilePointMapper.selectPilePointList(pilePoint);
    }

    /**
     * 根据基桩ID获取每个orderNum的最新点位数据
     * 
     * @param pileId 基桩ID
     * @return 点位信息集合
     */
    @Override
    public List<PilePoint> selectLatestPilePointByPileId(Long pileId)
    {
        return pilePointMapper.selectLatestPilePointByPileId(pileId);
    }
    
    /**
     * 根据基桩ID和orderNum查询点位列表，并包含室内环境数据
     * 
     * @param pileId 基桩ID
     * @param orderNum 插入顺序
     * @return 点位数据集合（包含室内环境数据）
     */
    @Override
    public List<PilePoint> selectPilePointListWithIndoorData(Long pileId, Integer orderNum)
    {
        return pilePointMapper.selectPilePointListWithIndoorData(pileId, orderNum);
    }

    /**
     * 新增点位信息
     * 
     * @param pilePoint 点位信息
     * @return 结果
     */
    @Override
    public int insertPilePoint(PilePoint pilePoint)
    {
        return pilePointMapper.insertPilePoint(pilePoint);
    }

    /**
     * 修改点位信息
     * 
     * @param pilePoint 点位信息
     * @return 结果
     */
    @Override
    public int updatePilePoint(PilePoint pilePoint)
    {
        return pilePointMapper.updatePilePoint(pilePoint);
    }

    /**
     * 批量删除点位信息
     * 
     * @param pointIds 需要删除的点位信息主键
     * @return 结果
     */
    @Override
    @Transactional
    public int deletePilePointByPointIds(Long[] pointIds)
    {
        // 删除点位关联的传感器数据
        pilePointMapper.deletePilePointByPointIds(pointIds);
        // 删除点位
        return pilePointMapper.deletePilePointByPointIds(pointIds);
    }

    /**
     * 删除点位信息信息
     * 
     * @param pointId 点位信息主键
     * @return 结果
     */
    @Override
    @Transactional
    public int deletePilePointByPointId(Long pointId)
    {
        // 删除点位关联的传感器数据
        pilePointMapper.deletePilePointByPointId(pointId);
        // 删除点位
        return pilePointMapper.deletePilePointByPointId(pointId);
    }

    @Override
    public int insertPilePointWithSubTable(PilePoint pilePoint) {
        return pilePointMapper.insertWithSubTable(pilePoint);
    }

    @Override
    public List<PilePoint> selectPilePointsByTimeRange(LocalDateTime start, LocalDateTime end) {
        return pilePointMapper.selectByTimeRangeWithSubTable(start, end);
    }

    @Override
    public PilePoint selectByYearMonthAndId(String yearMonth, Long pointId) {
        return pilePointMapper.selectByYearMonthAndId(yearMonth, pointId);
    }

    @Override
    public int updateByYearMonth(PilePoint pilePoint, String yearMonth) {
        return pilePointMapper.updateByYearMonth(pilePoint, yearMonth);
    }

    @Override
    public int deleteByYearMonthAndId(String yearMonth, Long pointId) {
        return pilePointMapper.deleteByYearMonthAndId(yearMonth, pointId);
    }

    @Override
    public int deleteByYearMonthAndIds(String currentYearMonth, Long[] pointIds) {
        return pilePointMapper.deleteByYearMonthAndIds(currentYearMonth, pointIds);
    }

    @Override
    public List<String> getExistingSubTables() {
        return pilePointMapper.selectExistingSubTables();
    }


} 