package com.ruoyi.device.mapper;

import java.time.LocalDateTime;
import java.util.List;
import com.ruoyi.device.domain.PilePoint;
import org.apache.ibatis.annotations.*;

/**
 * 点位信息Mapper接口
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@Mapper
public interface PilePointMapper 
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
     * @return 点位信息集合
     */
    public List<PilePoint> selectLatestPilePointByPileId(Long pileId);
    
    /**
     * 根据基桩ID和orderNum查询点位列表，并包含室内环境数据
     * 
     * @param pileId 基桩ID
     * @param orderNum 插入顺序
     * @return 点位数据集合（包含室内环境数据）
     */
    public List<PilePoint> selectPilePointListWithIndoorData(@Param("pileId") Long pileId, @Param("orderNum") Integer orderNum);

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
     * 删除点位信息
     * 
     * @param pointId 点位信息主键
     * @return 结果
     */
    public int deletePilePointByPointId(Long pointId);

    /**
     * 批量删除点位信息
     * 
     * @param pointIds 需要删除的数据主键集合
     * @return 结果
     */
    public int deletePilePointByPointIds(Long[] pointIds);
    
    /**
     * 通过基桩ID删除点位信息
     * 
     * @param pileId 基桩ID
     * @return 结果
     */
    public int deletePilePointByPileId(Long pileId);
    
    /**
     * 批量删除点位信息
     * 
     * @param pileIds 需要删除的基桩ID集合
     * @return 结果
     */
    public int deletePilePointByPileIds(Long[] pileIds);

    /**
     * 根据分表策略的插入
     * @param data
     * @return
     */
    @InsertProvider(type = com.ruoyi.device.mapper.provider.PilePointSqlProvider.class, method = "insertWithSubTable")
    int insertWithSubTable(@Param("data") PilePoint data);


    /**
     * 根据时间范围查询子表
     * @param start
     * @param end
     * @return
     */
    @SelectProvider(type = com.ruoyi.device.mapper.provider.PilePointSqlProvider.class, method = "selectByTimeRangeWithSubTable")
    @Results({
            @Result(property = "pointId", column = "point_id"),
            @Result(property = "pileId", column = "pile_id"),
            @Result(property = "orderNum", column = "order_num"),
            @Result(property = "concreteTemp", column = "concrete_temp"),
            @Result(property = "batteryLevel", column = "battery_level"),
            @Result(property = "status", column = "status"),
            @Result(property = "createBy", column = "create_by"),
            @Result(property = "createTime", column = "create_time"),
            @Result(property = "updateBy", column = "update_by"),
            @Result(property = "updateTime", column = "update_time"),
            @Result(property = "remark", column = "remark")
    })
    List<PilePoint> selectByTimeRangeWithSubTable(@Param("start") LocalDateTime start,
                                                  @Param("end") LocalDateTime end);


    @Select("SELECT * FROM pile_point_${yearMonth} WHERE point_id = #{pointId}")
    @Results({
            @Result(property = "pointId", column = "point_id"),
            @Result(property = "pileId", column = "pile_id"),
            @Result(property = "orderNum", column = "order_num"),
            @Result(property = "concreteTemp", column = "concrete_temp"),
            @Result(property = "batteryLevel", column = "battery_level"),
            @Result(property = "status", column = "status"),
            @Result(property = "createBy", column = "create_by"),
            @Result(property = "createTime", column = "create_time"),
            @Result(property = "updateBy", column = "update_by"),
            @Result(property = "updateTime", column = "update_time"),
            @Result(property = "remark", column = "remark")
    })
    PilePoint selectByYearMonthAndId(@Param("yearMonth") String yearMonth, @Param("pointId") Long pointId);


    int updateByYearMonth(@Param("data") PilePoint pilePoint, @Param("yearMonth") String yearMonth);

    int deleteByYearMonthAndId(@Param("yearMonth") String yearMonth, @Param("pointId") Long pointId);


    int deleteByYearMonthAndIds(@Param("yearMonth") String yearMonth, @Param("pointIds") Long[] pointIds);

    List<String> selectExistingSubTables();
} 