package com.ruoyi.device.service;

import java.util.List;
import com.ruoyi.device.domain.Pile;

/**
 * 基桩信息Service接口
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
public interface IPileService 
{
    /**
     * 查询基桩信息
     * 
     * @param pileId 基桩信息主键
     * @return 基桩信息
     */
    public Pile selectPileByPileId(Long pileId);


    public Pile selectPileByPileCode(String pileCode);

    /**
     * 查询基桩信息列表
     * 
     * @param pile 基桩信息
     * @return 基桩信息集合
     */
    public List<Pile> selectPileList(Pile pile);

    /**
     * 新增基桩信息
     * 
     * @param pile 基桩信息
     * @return 结果
     */
    public int insertPile(Pile pile);

    /**
     * 修改基桩信息
     * 
     * @param pile 基桩信息
     * @return 结果
     */
    public int updatePile(Pile pile);

    /**
     * 批量删除基桩信息
     * 
     * @param pileIds 需要删除的基桩信息主键集合
     * @return 结果
     */
    public int deletePileByPileIds(Long[] pileIds);

    /**
     * 删除基桩信息信息
     * 
     * @param pileId 基桩信息主键
     * @return 结果
     */
    public int deletePileByPileId(Long pileId);

    /**
     * 检查基桩名称是否唯一
     *
     * @param pileName 基桩名称
     * @return 结果
     */
    public int checkPileNameUnique(String pileName);

    /**
     * 检查基桩名称是否唯一（排除自身）
     *
     * @param pileName 基桩名称
     * @param pileId 基桩ID
     * @return 结果
     */
    public int checkPileNameUniqueExcludeSelf(String pileName, Long pileId);
}