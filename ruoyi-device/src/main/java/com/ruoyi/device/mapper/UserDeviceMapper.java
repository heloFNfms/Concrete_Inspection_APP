package com.ruoyi.device.mapper;

import java.util.List;
import com.ruoyi.device.domain.UserDevice;

/**
 * 用户设备关联Mapper接口
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
public interface UserDeviceMapper 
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
     * 删除用户设备关联
     * 
     * @param relationId 用户设备关联主键
     * @return 结果
     */
    public int deleteUserDeviceByRelationId(Long relationId);

    /**
     * 批量删除用户设备关联
     * 
     * @param relationIds 需要删除的数据主键集合
     * @return 结果
     */
    public int deleteUserDeviceByRelationIds(Long[] relationIds);
    
    /**
     * 通过设备ID删除用户设备关联信息
     * 
     * @param deviceId 设备ID
     * @return 结果
     */
    public int deleteUserDeviceByDeviceId(Long deviceId);
    
    /**
     * 批量删除用户设备关联
     * 
     * @param deviceIds 需要删除的设备ID集合
     * @return 结果
     */
    public int deleteUserDeviceByDeviceIds(Long[] deviceIds);
} 