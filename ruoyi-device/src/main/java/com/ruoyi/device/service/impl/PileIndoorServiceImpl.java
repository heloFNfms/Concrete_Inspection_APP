package com.ruoyi.device.service.impl;

import java.time.LocalDateTime;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.device.mapper.PileIndoorMapper;
import com.ruoyi.device.domain.PileIndoor;
import com.ruoyi.device.service.IPileIndoorService;

/**
 * 基桩室内环境记录Service业务层处理
 * 
 * @author ruoyi
 * @date 2024-06-25
 */
@Service
public class PileIndoorServiceImpl implements IPileIndoorService 
{
    @Autowired
    private PileIndoorMapper pileIndoorMapper;

    /**
     * 查询基桩室内环境记录
     * 
     * @param indoorId 基桩室内环境记录主键
     * @return 基桩室内环境记录
     */
    @Override
    public PileIndoor selectPileIndoorByIndoorId(Long indoorId)
    {
        return pileIndoorMapper.selectPileIndoorByIndoorId(indoorId);
    }

    /**
     * 查询基桩室内环境记录列表
     * 
     * @param pileIndoor 基桩室内环境记录
     * @return 基桩室内环境记录
     */
    @Override
    public List<PileIndoor> selectPileIndoorList(PileIndoor pileIndoor)
    {
        return pileIndoorMapper.selectPileIndoorList(pileIndoor);
    }
    
    /**
     * 查询基桩最新室内环境记录
     * 
     * @param pileId 基桩ID
     * @return 基桩室内环境记录
     */
    @Override
    public PileIndoor selectLatestPileIndoorByPileId(Long pileId)
    {
        return pileIndoorMapper.selectLatestPileIndoorByPileId(pileId);
    }

    /**
     * 新增基桩室内环境记录
     * 
     * @param pileIndoor 基桩室内环境记录
     * @return 结果
     */
    @Override
    public int insertPileIndoor(PileIndoor pileIndoor)
    {
        return pileIndoorMapper.insertPileIndoor(pileIndoor);
    }

    /**
     * 修改基桩室内环境记录
     * 
     * @param pileIndoor 基桩室内环境记录
     * @return 结果
     */
    @Override
    public int updatePileIndoor(PileIndoor pileIndoor)
    {
        return pileIndoorMapper.updatePileIndoor(pileIndoor);
    }

    /**
     * 批量删除基桩室内环境记录
     * 
     * @param indoorIds 需要删除的基桩室内环境记录主键
     * @return 结果
     */
    @Override
    public int deletePileIndoorByIndoorIds(Long[] indoorIds)
    {
        return pileIndoorMapper.deletePileIndoorByIndoorIds(indoorIds);
    }

    /**
     * 删除基桩室内环境记录信息
     * 
     * @param indoorId 基桩室内环境记录主键
     * @return 结果
     */
    @Override
    public int deletePileIndoorByIndoorId(Long indoorId)
    {
        return pileIndoorMapper.deletePileIndoorByIndoorId(indoorId);
    }

    @Override
    public int insertPileIndoorWithSubTable(PileIndoor pileIndoor) {
        return pileIndoorMapper.insertWithSubTable(pileIndoor);
    }

    @Override
    public List<PileIndoor> selectPileIndoorsByTimeRange(LocalDateTime start, LocalDateTime end) {
        return pileIndoorMapper.selectByTimeRangeWithSubTable(start, end);
    }

    @Override
    public PileIndoor selectByYearMonthAndId(String yearMonth, Long indoorId) {
        return pileIndoorMapper.selectByYearMonthAndId(yearMonth, indoorId);
    }

    @Override
    public int updateByYearMonth(PileIndoor pileIndoor, String yearMonth) {
        return pileIndoorMapper.updateByYearMonth(pileIndoor, yearMonth);
    }

    @Override
    public int deleteByYearMonthAndId(String yearMonth, Long indoorId) {
        return pileIndoorMapper.deleteByYearMonthAndId(yearMonth, indoorId);
    }

    @Override
    public int deleteByYearMonthAndIds(String currentYearMonth, Long[] indoorIds) {
        return pileIndoorMapper.deleteByYearMonthAndIds(currentYearMonth, indoorIds);
    }

    @Override
    public List<String> getExistingSubTables() {
        return pileIndoorMapper.selectExistingSubTables();
    }
} 