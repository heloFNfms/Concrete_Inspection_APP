package com.ruoyi.device.service;

import java.util.List;
import com.ruoyi.device.domain.DeviceGroup;

/**
 * 设备分组Service接口
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
public interface IDeviceGroupService 
{
    /**
     * 查询设备分组
     * 
     * @param groupId 设备分组主键
     * @return 设备分组
     */
    public DeviceGroup selectDeviceGroupByGroupId(Long groupId);

    /**
     * 查询设备分组列表
     * 
     * @param deviceGroup 设备分组
     * @return 设备分组集合
     */
    public List<DeviceGroup> selectDeviceGroupList(DeviceGroup deviceGroup);

    /**
     * 新增设备分组
     * 
     * @param deviceGroup 设备分组
     * @return 结果
     */
    public int insertDeviceGroup(DeviceGroup deviceGroup);

    /**
     * 修改设备分组
     * 
     * @param deviceGroup 设备分组
     * @return 结果
     */
    public int updateDeviceGroup(DeviceGroup deviceGroup);

    /**
     * 批量删除设备分组
     * 
     * @param groupIds 需要删除的设备分组主键集合
     * @return 结果
     */
    public int deleteDeviceGroupByGroupIds(Long[] groupIds);

    /**
     * 删除设备分组信息
     * 
     * @param groupId 设备分组主键
     * @return 结果
     */
    public int deleteDeviceGroupByGroupId(Long groupId);
} 