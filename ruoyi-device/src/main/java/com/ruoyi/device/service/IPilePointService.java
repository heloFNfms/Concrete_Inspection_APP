package com.ruoyi.device.service;

import java.time.LocalDateTime;
import java.util.List;
import com.ruoyi.device.domain.PilePoint;

/**
 * 点位信息Service接口
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
public interface IPilePointService 
{
    /**
     * 查询点位信息
     * 
     * @param pointId 点位信息主键
     * @return 点位信息
     */
    public PilePoint selectPilePointByPointId(Long pointId);

    /**
     * 查询点位信息列表
     * 
     * @param pilePoint 点位信息
     * @return 点位信息集合
     */
    public List<PilePoint> selectPilePointList(PilePoint pilePoint);
    
    /**
     * 根据基桩ID获取每个orderNum的最新点位数据
     * 
     * @param pileId 基桩ID
     * @return 点位数据集合
     */
    public List<PilePoint> selectLatestPilePointByPileId(Long pileId);
    
    /**
     * 根据基桩ID和orderNum查询点位列表，并包含室内环境数据
     * 
     * @param pileId 基桩ID
     * @param orderNum 插入顺序
     * @return 点位数据集合（包含室内环境数据）
     */
    public List<PilePoint> selectPilePointListWithIndoorData(Long pileId, Integer orderNum);
    
    /**
     * 新增点位信息
     * 
     * @param pilePoint 点位信息
     * @return 结果
     */
    public int insertPilePoint(PilePoint pilePoint);

    /**
     * 修改点位信息
     * 
     * @param pilePoint 点位信息
     * @return 结果
     */
    public int updatePilePoint(PilePoint pilePoint);

    /**
     * 批量删除点位信息
     * 
     * @param pointIds 需要删除的点位信息主键集合
     * @return 结果
     */
    public int deletePilePointByPointIds(Long[] pointIds);

    /**
     * 删除点位信息信息
     * 
     * @param pointId 点位信息主键
     * @return 结果
     */
    public int deletePilePointByPointId(Long pointId);

    /**
     * 根据分表策略插入点位信息
     *
     * @param pilePoint 点位信息
     * @return 插入结果
     */
    public int insertPilePointWithSubTable(PilePoint pilePoint);

    /**
     * 根据时间范围查询子表数据
     *
     * @param start 起始时间
     * @param end 截止时间
     * @return 点位信息集合
     */
    public List<PilePoint> selectPilePointsByTimeRange(LocalDateTime start, LocalDateTime end);


    /**
     * 根据年月和点位ID查询点位信息
     *
     * @param yearMonth 年月，格式yyyyMM
     * @param pointId 点位ID
     * @return 点位信息
     */
    public PilePoint selectByYearMonthAndId(String yearMonth, Long pointId);



    /**
     * 根据年月更新点位信息
     *
     * @param pilePoint 点位信息
     * @param yearMonth 年月，格式yyyyMM
     * @return 更新结果
     */
    public int updateByYearMonth(PilePoint pilePoint, String yearMonth);

    public int deleteByYearMonthAndId(String yearMonth, Long pointId);

    public int deleteByYearMonthAndIds(String yearMonth, Long[] pointIds);

    List<String> getExistingSubTables();
}