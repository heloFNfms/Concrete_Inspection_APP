package com.ruoyi.metal.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.metal.mapper.MetalPartsMapper;
import com.ruoyi.metal.domain.MetalParts;
import com.ruoyi.metal.service.IMetalPartsService;

/**
 * metal_partService业务层处理
 * 
 * @author ruoyi
 * @date 2024-12-07
 */
@Service
public class MetalPartsServiceImpl implements IMetalPartsService 
{
    @Autowired
    private MetalPartsMapper metalPartsMapper;

    /**
     * 查询metal_part
     * 
     * @param partId metal_part主键
     * @return metal_part
     */
    @Override
    public MetalParts selectMetalPartsByPartId(Long partId)
    {
        return metalPartsMapper.selectMetalPartsByPartId(partId);
    }

    /**
     * 查询metal_part列表
     * 
     * @param metalParts metal_part
     * @return metal_part
     */
    @Override
    public List<MetalParts> selectMetalPartsList(MetalParts metalParts)
    {
        return metalPartsMapper.selectMetalPartsList(metalParts);
    }

    /**
     * 新增metal_part
     * 
     * @param metalParts metal_part
     * @return 结果
     */
    @Override
    public int insertMetalParts(MetalParts metalParts)
    {
        return metalPartsMapper.insertMetalParts(metalParts);
    }

    /**
     * 修改metal_part
     * 
     * @param metalParts metal_part
     * @return 结果
     */
    @Override
    public int updateMetalParts(MetalParts metalParts)
    {
        return metalPartsMapper.updateMetalParts(metalParts);
    }

    /**
     * 批量删除metal_part
     * 
     * @param partIds 需要删除的metal_part主键
     * @return 结果
     */
    @Override
    public int deleteMetalPartsByPartIds(Long[] partIds)
    {
        return metalPartsMapper.deleteMetalPartsByPartIds(partIds);
    }

    /**
     * 删除metal_part信息
     * 
     * @param partId metal_part主键
     * @return 结果
     */
    @Override
    public int deleteMetalPartsByPartId(Long partId)
    {
        return metalPartsMapper.deleteMetalPartsByPartId(partId);
    }
}
