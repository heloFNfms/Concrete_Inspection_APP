package com.ruoyi.device.service;

import java.time.LocalDateTime;
import java.util.List;
import com.ruoyi.device.domain.PileIndoor;
import com.ruoyi.device.domain.PileIndoor;

/**
 * 基桩室内环境记录Service接口
 * 
 * @author ruoyi
 * @date 2024-06-25
 */
public interface IPileIndoorService 
{
    /**
     * 查询基桩室内环境记录
     * 
     * @param indoorId 基桩室内环境记录主键
     * @return 基桩室内环境记录
     */
    public PileIndoor selectPileIndoorByIndoorId(Long indoorId);

    /**
     * 查询基桩室内环境记录列表
     * 
     * @param pileIndoor 基桩室内环境记录
     * @return 基桩室内环境记录集合
     */
    public List<PileIndoor> selectPileIndoorList(PileIndoor pileIndoor);
    
    /**
     * 查询基桩最新室内环境记录
     * 
     * @param pileId 基桩ID
     * @return 基桩室内环境记录
     */
    public PileIndoor selectLatestPileIndoorByPileId(Long pileId);

    /**
     * 新增基桩室内环境记录
     * 
     * @param pileIndoor 基桩室内环境记录
     * @return 结果
     */
    public int insertPileIndoor(PileIndoor pileIndoor);

    /**
     * 修改基桩室内环境记录
     * 
     * @param pileIndoor 基桩室内环境记录
     * @return 结果
     */
    public int updatePileIndoor(PileIndoor pileIndoor);

    /**
     * 批量删除基桩室内环境记录
     * 
     * @param indoorIds 需要删除的基桩室内环境记录主键集合
     * @return 结果
     */
    public int deletePileIndoorByIndoorIds(Long[] indoorIds);

    /**
     * 删除基桩室内环境记录信息
     * 
     * @param indoorId 基桩室内环境记录主键
     * @return 结果
     */
    public int deletePileIndoorByIndoorId(Long indoorId);






    /**
     * 根据分表策略插入室内信息
     *
     * @param pileIndoor 室内信息
     * @return 插入结果
     */
    int insertPileIndoorWithSubTable(PileIndoor pileIndoor);

    /**
     * 根据时间范围查询子表数据
     *
     * @param start 起始时间
     * @param end 截止时间
     * @return 点位信息集合
     */
    List<PileIndoor> selectPileIndoorsByTimeRange(LocalDateTime start, LocalDateTime end);


    /**
     * 根据年月和点位ID查询点位信息
     *
     * @param yearMonth 年月，格式yyyyMM
     * @param indoorId 点位ID
     * @return 点位信息
     */
    PileIndoor selectByYearMonthAndId(String yearMonth, Long indoorId);



    /**
     * 根据年月更新点位信息
     *
     * @param pileIndoor 点位信息
     * @param yearMonth 年月，格式yyyyMM
     * @return 更新结果
     */
    int updateByYearMonth(PileIndoor pileIndoor, String yearMonth);

    int deleteByYearMonthAndId(String yearMonth, Long indoorId);

    int deleteByYearMonthAndIds(String currentYearMonth, Long[] indoorIds);

    List<String> getExistingSubTables();
} 