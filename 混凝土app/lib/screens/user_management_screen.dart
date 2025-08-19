import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'user_form_screen.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _filteredUsers = [];
  bool _isLoading = true;
  String? _selectedStatus;

  final List<Map<String, String>> _statusOptions = [
    {'value': '', 'label': '全部状态'},
    {'value': '0', 'label': '正常'},
    {'value': '1', 'label': '停用'},
  ];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final token = await StorageService().getString('auth_token');
      if (token == null) {
        throw Exception('未找到登录令牌');
      }

      final response = await _apiService.getUserList(
        token,
        userName: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
        status: _selectedStatus?.isEmpty == true ? null : _selectedStatus,
      );

      if (response['code'] == 200) {
        setState(() {
          _users = List<Map<String, dynamic>>.from(response['rows'] ?? []);
          _filteredUsers = _users;
          _isLoading = false;
        });
      } else {
        throw Exception(response['msg'] ?? '获取用户列表失败');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载用户列表失败: $e')));
      }
    }
  }

  void _filterUsers() {
    setState(() {
      _filteredUsers = _users.where((user) {
        final searchText = _searchController.text.toLowerCase();
        final matchesSearch =
            searchText.isEmpty ||
            (user['userName']?.toString().toLowerCase().contains(searchText) ??
                false) ||
            (user['nickName']?.toString().toLowerCase().contains(searchText) ??
                false) ||
            (user['phonenumber']?.toString().contains(_searchController.text) ??
                false);

        final matchesStatus =
            _selectedStatus == null ||
            _selectedStatus!.isEmpty ||
            user['status']?.toString() == _selectedStatus;

        return matchesSearch && matchesStatus;
      }).toList();
    });
  }

  Future<void> _deleteUser(Map<String, dynamic> user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除用户 "${user['userName']}" 吗？'),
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

        final response = await _apiService.deleteUser(token, user['userId']);

        if (response['code'] == 200) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('删除用户成功')));
          }
          _loadUsers();
        } else {
          throw Exception(response['msg'] ?? '删除用户失败');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('删除用户失败: $e')));
        }
      }
    }
  }

  Future<void> _toggleUserStatus(Map<String, dynamic> user) async {
    try {
      final token = await StorageService().getString('auth_token');
      if (token == null) {
        throw Exception('未找到登录令牌');
      }

      final newStatus = user['status'] == '0' ? '1' : '0';
      final response = await _apiService.changeUserStatus(
        token,
        user['userId'],
        newStatus,
      );

      if (response['code'] == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${newStatus == '0' ? '启用' : '停用'}用户成功')),
          );
        }
        _loadUsers();
      } else {
        throw Exception(response['msg'] ?? '修改用户状态失败');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('修改用户状态失败: $e')));
      }
    }
  }

  Future<void> _resetUserPassword(Map<String, dynamic> user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认重置密码'),
        content: Text('确定要重置用户 "${user['userName']}" 的密码吗？\n重置后密码为：123456'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('确认重置'),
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

        final response = await _apiService.resetUserPassword(
          token,
          user['userId'],
          '123456',
        );

        if (response['code'] == 200) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('重置密码成功，新密码为：123456')));
          }
        } else {
          throw Exception(response['msg'] ?? '重置密码失败');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('重置密码失败: $e')));
        }
      }
    }
  }

  void _navigateToUserForm([Map<String, dynamic>? user]) async {
    final result = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => UserFormScreen(user: user)));

    if (result == true) {
      _loadUsers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '用户管理',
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
            onPressed: () => _navigateToUserForm(),
          ),
        ],
      ),
      body: Column(
        children: [
          // 搜索和筛选区域
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              children: [
                // 搜索框
                StatefulBuilder(
                  builder: (context, setSearchState) {
                    return TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: '搜索用户名、昵称或手机号',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setSearchState(() {});
                                  _filterUsers();
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      onChanged: (value) {
                        setSearchState(() {});
                        _filterUsers();
                      },
                    );
                  },
                ),
                const SizedBox(height: 12),
                // 状态筛选
                Row(
                  children: [
                    const Text(
                      '状态：',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedStatus ?? '',
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: _statusOptions.map((option) {
                          return DropdownMenuItem<String>(
                            value: option['value'],
                            child: Text(option['label']!),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value;
                          });
                          _loadUsers();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _loadUsers,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[600],
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('搜索'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // 用户列表
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredUsers.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          '暂无用户数据',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadUsers,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = _filteredUsers[index];
                        return _buildUserCard(user);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    final isActive = user['status'] == '0';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 用户基本信息
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: isActive
                      ? Colors.blue[100]
                      : Colors.grey[300],
                  child: Icon(
                    Icons.person,
                    color: isActive ? Colors.blue[600] : Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            user['userName'] ?? '',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? Colors.green[100]
                                  : Colors.red[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              isActive ? '正常' : '停用',
                              style: TextStyle(
                                fontSize: 12,
                                color: isActive
                                    ? Colors.green[700]
                                    : Colors.red[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user['nickName'] ?? '',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 用户详细信息
            _buildInfoRow('部门', user['dept']?['deptName'] ?? '未分配'),
            _buildInfoRow('手机号', user['phonenumber'] ?? ''),
            _buildInfoRow('邮箱', user['email'] ?? ''),
            _buildInfoRow('创建时间', user['createTime'] ?? ''),
            const SizedBox(height: 12),
            // 操作按钮
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  icon: Icons.edit,
                  label: '编辑',
                  color: Colors.blue,
                  onPressed: () => _navigateToUserForm(user),
                ),
                _buildActionButton(
                  icon: isActive ? Icons.block : Icons.check_circle,
                  label: isActive ? '停用' : '启用',
                  color: isActive ? Colors.orange : Colors.green,
                  onPressed: () => _toggleUserStatus(user),
                ),
                _buildActionButton(
                  icon: Icons.lock_reset,
                  label: '重置密码',
                  color: Colors.purple,
                  onPressed: () => _resetUserPassword(user),
                ),
                if ((user['userId'] as int?) != 1) // 不允许删除管理员
                  _buildActionButton(
                    icon: Icons.delete,
                    label: '删除',
                    color: Colors.red,
                    onPressed: () => _deleteUser(user),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Text(
              '$label：',
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '未设置' : value,
              style: TextStyle(
                fontSize: 13,
                color: value.isEmpty ? Colors.grey[400] : Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color.withValues(alpha: 0.1),
            foregroundColor: color,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18),
              const SizedBox(height: 2),
              Text(label, style: const TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
