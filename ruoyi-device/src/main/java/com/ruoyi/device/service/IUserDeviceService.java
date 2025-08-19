package com.ruoyi.device.service;

import java.util.List;
import com.ruoyi.device.domain.UserDevice;

/**
 * 用户设备关联Service接口
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
public interface IUserDeviceService 
{
    /**
     * 查询用户设备关联
     * 
     * @param relationId 用户设备关联主键
     * @return 用户设备关联
     */
    public UserDevice selectUserDeviceByRelationId(Long relationId);

    /**
     * 查询用户设备关联列表
     * 
     * @param userDevice 用户设备关联
     * @return 用户设备关联集合
     */
    public List<UserDevice> selectUserDeviceList(UserDevice userDevice);

    /**
     * 新增用户设备关联
     * 
     * @param userDevice 用户设备关联
     * @return 结果
     */
    public int insertUserDevice(UserDevice userDevice);

    /**
     * 修改用户设备关联
     * 
     * @param userDevice 用户设备关联
     * @return 结果
     */
    public int updateUserDevice(UserDevice userDevice);

    /**
     * 批量删除用户设备关联
     * 
     * @param relationIds 需要删除的用户设备关联主键集合
     * @return 结果
     */
    public int deleteUserDeviceByRelationIds(Long[] relationIds);

    /**
     * 删除用户设备关联信息
     * 
     * @param relationId 用户设备关联主键
     * @return 结果
     */
    public int deleteUserDeviceByRelationId(Long relationId);
} 