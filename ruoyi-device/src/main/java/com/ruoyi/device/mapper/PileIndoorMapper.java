package com.ruoyi.device.mapper;

import java.time.LocalDateTime;
import java.util.List;
import com.ruoyi.device.domain.PileIndoor;
import com.ruoyi.device.domain.PilePoint;
import org.apache.ibatis.annotations.*;

/**
 * 基桩室内环境记录Mapper接口
 * 
 * @author ruoyi
 * @date 2024-06-25
 */
public interface PileIndoorMapper 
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
     * 删除基桩室内环境记录
     * 
     * @param indoorId 基桩室内环境记录主键
     * @return 结果
     */
    public int deletePileIndoorByIndoorId(Long indoorId);

    /**
     * 批量删除基桩室内环境记录
     * 
     * @param indoorIds 需要删除的数据主键集合
     * @return 结果
     */
    public int deletePileIndoorByIndoorIds(Long[] indoorIds);
    
    /**
     * 通过基桩ID删除基桩室内环境记录
     * 
     * @param pileId 基桩ID
     * @return 结果
     */
    public int deletePileIndoorByPileId(Long pileId);
    
    /**
     * 批量删除基桩室内环境记录
     * 
     * @param pileIds 需要删除的基桩ID集合
     * @return 结果
     */
    public int deletePileIndoorByPileIds(Long[] pileIds);


    // 插入带分表逻辑
    @InsertProvider(type = com.ruoyi.device.mapper.provider.PileIndoorSqlProvider.class, method = "insertWithSubTable")
    int insertWithSubTable(@Param("data") PileIndoor pileIndoor);

    // 时间范围查询（跨多张分表）
    @SelectProvider(type = com.ruoyi.device.mapper.provider.PileIndoorSqlProvider.class, method = "selectByTimeRangeWithSubTable")
    @Results({
            @Result(property = "indoorId", column = "indoor_id"),
            @Result(property = "pileId", column = "pile_id"),
            @Result(property = "indoorTemp", column = "indoor_temp"),
            @Result(property = "indoorHumidity", column = "indoor_humidity"),
            @Result(property = "coLevel", column = "co_level"),
            @Result(property = "recordTime", column = "record_time"),
            @Result(property = "createBy", column = "create_by"),
            @Result(property = "createTime", column = "create_time"),
            @Result(property = "remark", column = "remark")
    })
    List<PileIndoor> selectByTimeRangeWithSubTable(@Param("start") LocalDateTime start,
                                                   @Param("end") LocalDateTime end);

    // 查询某张分表中某条数据
    @Select("SELECT * FROM pile_indoor_${yearMonth} WHERE indoor_id = #{indoorId}")
    @Results({
            @Result(property = "indoorId", column = "indoor_id"),
            @Result(property = "pileId", column = "pile_id"),
            @Result(property = "indoorTemp", column = "indoor_temp"),
            @Result(property = "indoorHumidity", column = "indoor_humidity"),
            @Result(property = "coLevel", column = "co_level"),
            @Result(property = "recordTime", column = "record_time"),
            @Result(property = "createBy", column = "create_by"),
            @Result(property = "createTime", column = "create_time"),
            @Result(property = "remark", column = "remark")
    })
    PileIndoor selectByYearMonthAndId(@Param("yearMonth") String yearMonth, @Param("indoorId") Long indoorId);

    int updateByYearMonth(@Param("data") PileIndoor pileIndoor, @Param("yearMonth") String yearMonth);

    int deleteByYearMonthAndId(@Param("yearMonth") String yearMonth, @Param("indoorId") Long indoorId);

    int deleteByYearMonthAndIds(@Param("yearMonth") String yearMonth, @Param("indoorIds") Long[] indoorIds);

    List<String> selectExistingSubTables();

}