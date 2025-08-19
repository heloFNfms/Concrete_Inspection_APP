import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'role_form_screen.dart';

class RoleManagementScreen extends StatefulWidget {
  const RoleManagementScreen({super.key});

  @override
  State<RoleManagementScreen> createState() => _RoleManagementScreenState();
}

class _RoleManagementScreenState extends State<RoleManagementScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _roles = [];
  List<Map<String, dynamic>> _filteredRoles = [];
  bool _isLoading = false;
  String _selectedStatus = '全部';

  final List<String> _statusOptions = ['全部', '正常', '停用'];

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // 加载角色列表
  Future<void> _loadRoles() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final token = await StorageService().getString('auth_token');
      if (token == null) {
        throw Exception('未找到登录令牌');
      }

      final response = await _apiService.getRoleList(token);

      if (response['code'] == 200) {
        setState(() {
          _roles = List<Map<String, dynamic>>.from(response['rows'] ?? []);
          _filteredRoles = List.from(_roles);
        });
      } else {
        throw Exception(response['msg'] ?? '获取角色列表失败');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载角色列表失败: $e')));
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // 搜索和筛选角色
  void _filterRoles() {
    setState(() {
      _filteredRoles = _roles.where((role) {
        final matchesSearch =
            _searchController.text.isEmpty ||
            role['roleName']?.toString().toLowerCase().contains(
                  _searchController.text.toLowerCase(),
                ) ==
                true ||
            role['roleKey']?.toString().toLowerCase().contains(
                  _searchController.text.toLowerCase(),
                ) ==
                true;

        final matchesStatus =
            _selectedStatus == '全部' ||
            (_selectedStatus == '正常' && role['status'] == '0') ||
            (_selectedStatus == '停用' && role['status'] == '1');

        return matchesSearch && matchesStatus;
      }).toList();
    });
  }

  // 删除角色
  Future<void> _deleteRole(Map<String, dynamic> role) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除角色 "${role['roleName']}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final token = await StorageService().getString('auth_token');
        if (token == null) {
          throw Exception('未找到登录令牌');
        }

        final response = await _apiService.deleteRole(token, role['roleId']);

        if (response['code'] == 200) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('删除成功')));
            _loadRoles();
          }
        } else {
          throw Exception(response['msg'] ?? '删除失败');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('删除失败: $e')));
        }
      }
    }
  }

  // 切换角色状态
  Future<void> _toggleRoleStatus(Map<String, dynamic> role) async {
    final newStatus = role['status'] == '0' ? '1' : '0';
    final action = newStatus == '0' ? '启用' : '停用';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('确认$action'),
        content: Text('确定要$action角色 "${role['roleName']}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final token = await StorageService().getString('auth_token');
        if (token == null) {
          throw Exception('未找到登录令牌');
        }

        final response = await _apiService.changeRoleStatus(
          token,
          role['roleId'],
          newStatus,
        );

        if (response['code'] == 200) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('$action成功')));
            _loadRoles();
          }
        } else {
          throw Exception(response['msg'] ?? '$action失败');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('$action失败: $e')));
        }
      }
    }
  }

  // 导航到角色表单页面
  Future<void> _navigateToRoleForm([Map<String, dynamic>? role]) async {
    final result = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => RoleFormScreen(role: role)));

    if (result == true) {
      _loadRoles();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '角色管理',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue[600],
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _navigateToRoleForm(),
            tooltip: '添加角色',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[50]!, Colors.white],
          ),
        ),
        child: Column(
          children: [
            // 搜索和筛选区域
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // 搜索框
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: '搜索角色名称或权限字符',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    onChanged: (value) => _filterRoles(),
                  ),
                  const SizedBox(height: 12),
                  // 状态筛选
                  Row(
                    children: [
                      const Text(
                        '状态: ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Expanded(
                        child: DropdownButton<String>(
                          value: _selectedStatus,
                          isExpanded: true,
                          items: _statusOptions.map((status) {
                            return DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedStatus = value!;
                            });
                            _filterRoles();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // 角色列表
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredRoles.isEmpty
                  ? const Center(
                      child: Text(
                        '暂无角色数据',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadRoles,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredRoles.length,
                        itemBuilder: (context, index) {
                          return _buildRoleCard(_filteredRoles[index]);
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // 构建角色卡片
  Widget _buildRoleCard(Map<String, dynamic> role) {
    final isActive = role['status'] == '0';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 角色基本信息
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        role['roleName'] ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '权限字符: ${role['roleKey'] ?? ''}',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isActive ? Colors.green[100] : Colors.red[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isActive ? '正常' : '停用',
                    style: TextStyle(
                      fontSize: 12,
                      color: isActive ? Colors.green[800] : Colors.red[800],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 角色详细信息
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (role['remark'] != null &&
                    role['remark'].toString().isNotEmpty)
                  _buildInfoRow('备注', role['remark']),
                _buildInfoRow('排序', role['roleSort']?.toString() ?? '0'),
                _buildInfoRow('数据权限', _getDataScopeText(role['dataScope'])),
                _buildInfoRow('创建时间', role['createTime'] ?? ''),
              ],
            ),
            const SizedBox(height: 12),
            // 操作按钮
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _navigateToRoleForm(role),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('编辑'),
                  style: TextButton.styleFrom(foregroundColor: Colors.blue),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _toggleRoleStatus(role),
                  icon: Icon(
                    isActive ? Icons.block : Icons.check_circle,
                    size: 16,
                  ),
                  label: Text(isActive ? '停用' : '启用'),
                  style: TextButton.styleFrom(
                    foregroundColor: isActive ? Colors.orange : Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _deleteRole(role),
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('删除'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 构建信息行
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  // 获取数据权限文本
  String _getDataScopeText(String? dataScope) {
    switch (dataScope) {
      case '1':
        return '全部数据权限';
      case '2':
        return '自定数据权限';
      case '3':
        return '本部门数据权限';
      case '4':
        return '本部门及以下数据权限';
      case '5':
        return '仅本人数据权限';
      default:
        return '未知';
    }
  }
}
