package com.ruoyi.device.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.device.mapper.UserDeviceMapper;
import com.ruoyi.device.domain.UserDevice;
import com.ruoyi.device.service.IUserDeviceService;

/**
 * 用户设备关联Service业务层处理
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@Service
public class UserDeviceServiceImpl implements IUserDeviceService 
{
    @Autowired
    private UserDeviceMapper userDeviceMapper;

    /**
     * 查询用户设备关联
     * 
     * @param relationId 用户设备关联主键
     * @return 用户设备关联
     */
    @Override
    public UserDevice selectUserDeviceByRelationId(Long relationId)
    {
        return userDeviceMapper.selectUserDeviceByRelationId(relationId);
    }

    /**
     * 查询用户设备关联列表
     * 
     * @param userDevice 用户设备关联
     * @return 用户设备关联
     */
    @Override
    public List<UserDevice> selectUserDeviceList(UserDevice userDevice)
    {
        return userDeviceMapper.selectUserDeviceList(userDevice);
    }

    /**
     * 新增用户设备关联
     * 
     * @param userDevice 用户设备关联
     * @return 结果
     */
    @Override
    public int insertUserDevice(UserDevice userDevice)
    {
        return userDeviceMapper.insertUserDevice(userDevice);
    }

    /**
     * 修改用户设备关联
     * 
     * @param userDevice 用户设备关联
     * @return 结果
     */
    @Override
    public int updateUserDevice(UserDevice userDevice)
    {
        return userDeviceMapper.updateUserDevice(userDevice);
    }

    /**
     * 批量删除用户设备关联
     * 
     * @param relationIds 需要删除的用户设备关联主键
     * @return 结果
     */
    @Override
    public int deleteUserDeviceByRelationIds(Long[] relationIds)
    {
        return userDeviceMapper.deleteUserDeviceByRelationIds(relationIds);
    }

    /**
     * 删除用户设备关联信息
     * 
     * @param relationId 用户设备关联主键
     * @return 结果
     */
    @Override
    public int deleteUserDeviceByRelationId(Long relationId)
    {
        return userDeviceMapper.deleteUserDeviceByRelationId(relationId);
    }
} 