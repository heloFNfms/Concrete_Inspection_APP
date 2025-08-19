package com.ruoyi.metal.service;

import java.util.List;
import com.ruoyi.metal.domain.MetalParts;

/**
 * metal_partService接口
 * 
 * @author ruoyi
 * @date 2024-12-07
 */
public interface IMetalPartsService 
{
    /**
     * 查询metal_part
     * 
     * @param partId metal_part主键
     * @return metal_part
     */
    public MetalParts selectMetalPartsByPartId(Long partId);

    /**
     * 查询metal_part列表
     * 
     * @param metalParts metal_part
     * @return metal_part集合
     */
    public List<MetalParts> selectMetalPartsList(MetalParts metalParts);

    /**
     * 新增metal_part
     * 
     * @param metalParts metal_part
     * @return 结果
     */
    public int insertMetalParts(MetalParts metalParts);

    /**
     * 修改metal_part
     * 
     * @param metalParts metal_part
     * @return 结果
     */
    public int updateMetalParts(MetalParts metalParts);

    /**
     * 批量删除metal_part
     * 
     * @param partIds 需要删除的metal_part主键集合
     * @return 结果
     */
    public int deleteMetalPartsByPartIds(Long[] partIds);

    /**
     * 删除metal_part信息
     * 
     * @param partId metal_part主键
     * @return 结果
     */
    public int deleteMetalPartsByPartId(Long partId);
}
