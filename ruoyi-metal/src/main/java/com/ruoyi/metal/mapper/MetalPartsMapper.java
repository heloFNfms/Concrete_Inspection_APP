package com.ruoyi.metal.mapper;

import java.util.List;
import com.ruoyi.metal.domain.MetalParts;

/**
 * metal_partMapper接口
 * 
 * @author ruoyi
 * @date 2024-12-07
 */
public interface MetalPartsMapper 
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
     * 删除metal_part
     * 
     * @param partId metal_part主键
     * @return 结果
     */
    public int deleteMetalPartsByPartId(Long partId);

    /**
     * 批量删除metal_part
     * 
     * @param partIds 需要删除的数据主键集合
     * @return 结果
     */
    public int deleteMetalPartsByPartIds(Long[] partIds);
}
