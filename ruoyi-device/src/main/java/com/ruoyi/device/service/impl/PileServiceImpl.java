package com.ruoyi.device.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.device.mapper.PileMapper;
import com.ruoyi.device.mapper.PilePointMapper;
import com.ruoyi.device.mapper.PileIndoorMapper;
import com.ruoyi.device.domain.Pile;
import com.ruoyi.device.domain.PileIndoor;
import com.ruoyi.device.service.IPileService;

/**
 * 基桩信息Service业务层处理
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@Service
public class PileServiceImpl implements IPileService 
{
    @Autowired
    private PileMapper pileMapper;
    
    @Autowired
    private PilePointMapper pilePointMapper;
    
    @Autowired
    private PileIndoorMapper pileIndoorMapper;

    /**
     * 查询基桩信息
     * 
     * @param pileId 基桩信息主键
     * @return 基桩信息
     */
    @Override
    public Pile selectPileByPileId(Long pileId)
    {
        Pile pile = pileMapper.selectPileByPileId(pileId);
        if (pile != null) {
            // 获取最新室内环境数据
            PileIndoor latestIndoor = pileIndoorMapper.selectLatestPileIndoorByPileId(pileId);
            if (latestIndoor != null) {
                pile.setIndoorTemp(latestIndoor.getIndoorTemp());
                pile.setIndoorHumidity(latestIndoor.getIndoorHumidity());
                pile.setCoLevel(latestIndoor.getCoLevel());
            }
        }
        return pile;
    }

    @Override
    public Pile selectPileByPileCode(String pileCode) {
        return pileMapper.selectPileByPileCode(pileCode);
    }

    /**
     * 查询基桩信息列表
     * 
     * @param pile 基桩信息
     * @return 基桩信息
     */
    @Override
    public List<Pile> selectPileList(Pile pile)
    {
        List<Pile> pileList = pileMapper.selectPileList(pile);
        // 获取每个基桩的最新室内环境数据
        for (Pile p : pileList) {
            PileIndoor latestIndoor = pileIndoorMapper.selectLatestPileIndoorByPileId(p.getPileId());
            if (latestIndoor != null) {
                p.setIndoorTemp(latestIndoor.getIndoorTemp());
                p.setIndoorHumidity(latestIndoor.getIndoorHumidity());
                p.setCoLevel(latestIndoor.getCoLevel());
            }
        }
        return pileList;
    }

    /**
     * 新增基桩信息
     * 
     * @param pile 基桩信息
     * @return 结果
     */
    @Override
    public int insertPile(Pile pile)
    {
        // 检查基桩名称是否唯一
        if (pileMapper.checkPileNameUnique(pile.getPileName()) > 0) {
            throw new RuntimeException("新增基桩'" + pile.getPileName() + "'失败，基桩名称已存在");
        }
        return pileMapper.insertPile(pile);
    }

    /**
     * 修改基桩信息
     * 
     * @param pile 基桩信息
     * @return 结果
     */
    @Override
    public int updatePile(Pile pile)
    {
        // 检查基桩名称是否唯一
        if (pileMapper.checkPileNameUniqueExcludeSelf(pile.getPileName(), pile.getPileId()) > 0) {
            throw new RuntimeException("修改基桩'" + pile.getPileName() + "'失败，基桩名称已存在");
        }
        return pileMapper.updatePile(pile);
    }

    /**
     * 批量删除基桩信息
     * 
     * @param pileIds 需要删除的基桩信息主键
     * @return 结果
     */
    @Override
    @Transactional
    public int deletePileByPileIds(Long[] pileIds)
    {
        // 删除基桩关联的点位
        pilePointMapper.deletePilePointByPileIds(pileIds);
        // 删除基桩关联的室内环境记录
        pileIndoorMapper.deletePileIndoorByPileIds(pileIds);
        // 删除基桩
        return pileMapper.deletePileByPileIds(pileIds);
    }

    /**
     * 删除基桩信息信息
     * 
     * @param pileId 基桩信息主键
     * @return 结果
     */
    @Override
    @Transactional
    public int deletePileByPileId(Long pileId)
    {
        // 删除基桩关联的点位
        pilePointMapper.deletePilePointByPileId(pileId);
        // 删除基桩关联的室内环境记录
        pileIndoorMapper.deletePileIndoorByPileId(pileId);
        // 删除基桩
        return pileMapper.deletePileByPileId(pileId);
    }

    @Override
    public int checkPileNameUnique(String pileName) {
        return pileMapper.checkPileNameUnique(pileName);
    }

    @Override
    public int checkPileNameUniqueExcludeSelf(String pileName, Long pileId) {
        return pileMapper.checkPileNameUniqueExcludeSelf(pileName, pileId);
    }
}