import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class UserFormScreen extends StatefulWidget {
  final Map<String, dynamic>? user;

  const UserFormScreen({super.key, this.user});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();

  // 表单控制器
  final _userNameController = TextEditingController();
  final _nickNameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _remarkController = TextEditingController();

  // 表单数据
  String _selectedSex = '0'; // 0-男, 1-女, 2-未知
  String _selectedStatus = '0'; // 0-正常, 1-停用
  int? _selectedDeptId;
  List<int> _selectedPostIds = [];
  List<int> _selectedRoleIds = [];

  // 选项数据
  List<Map<String, dynamic>> _deptOptions = [];
  List<Map<String, dynamic>> _postOptions = [];
  List<Map<String, dynamic>> _roleOptions = [];

  bool _isLoading = false;
  bool _isEdit = false;
  bool _obscurePassword = true;

  final List<Map<String, String>> _sexOptions = [
    {'value': '0', 'label': '男'},
    {'value': '1', 'label': '女'},
    {'value': '2', 'label': '未知'},
  ];

  final List<Map<String, String>> _statusOptions = [
    {'value': '0', 'label': '正常'},
    {'value': '1', 'label': '停用'},
  ];

  @override
  void initState() {
    super.initState();
    _isEdit = widget.user != null;
    _initializeForm();
    _loadFormData();
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _nickNameController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  void _initializeForm() {
    if (_isEdit && widget.user != null) {
      final user = widget.user!;
      _userNameController.text = user['userName'] ?? '';
      _nickNameController.text = user['nickName'] ?? '';
      _phoneController.text = user['phonenumber'] ?? '';
      _emailController.text = user['email'] ?? '';
      _remarkController.text = user['remark'] ?? '';
      _selectedSex = user['sex']?.toString() ?? '0';
      _selectedStatus = user['status']?.toString() ?? '0';
      _selectedDeptId = user['deptId'];

      // 处理岗位和角色
      if (user['postIds'] != null) {
        _selectedPostIds = List<int>.from(user['postIds']);
      }
      if (user['roleIds'] != null) {
        _selectedRoleIds = List<int>.from(user['roleIds']);
      }
    }
  }

  Future<void> _loadFormData() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final token = await StorageService().getString('auth_token');
      if (token == null) {
        throw Exception('未找到登录令牌');
      }

      // 加载部门、岗位、角色数据
      final futures = await Future.wait([
        _apiService.getDeptTree(token),
        _apiService.getPostList(token),
        _apiService.getRoleList(token),
      ]);

      setState(() {
        if (futures[0]['code'] == 200) {
          _deptOptions = _flattenDeptTree(futures[0]['data'] ?? []);
        }
        if (futures[1]['code'] == 200) {
          _postOptions = List<Map<String, dynamic>>.from(
            futures[1]['rows'] ?? [],
          );
        }
        if (futures[2]['code'] == 200) {
          _roleOptions = List<Map<String, dynamic>>.from(
            futures[2]['rows'] ?? [],
          );
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载表单数据失败: $e')));
      }
    }
  }

  List<Map<String, dynamic>> _flattenDeptTree(List<dynamic> tree) {
    List<Map<String, dynamic>> result = [];

    void flatten(List<dynamic> nodes, String prefix) {
      for (var node in nodes) {
        result.add({
          'id': node['id'],
          'label': '$prefix${node['label']}',
          'deptName': node['label'],
        });

        if (node['children'] != null && node['children'].isNotEmpty) {
          flatten(node['children'], '$prefix${node['label']} / ');
        }
      }
    }

    flatten(tree, '');
    return result;
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      setState(() {
        _isLoading = true;
      });

      final token = await StorageService().getString('auth_token');
      if (token == null) {
        throw Exception('未找到登录令牌');
      }

      final userData = {
        'userName': _userNameController.text.trim(),
        'nickName': _nickNameController.text.trim(),
        'phonenumber': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'sex': _selectedSex,
        'status': _selectedStatus,
        'deptId': _selectedDeptId,
        'postIds': _selectedPostIds,
        'roleIds': _selectedRoleIds,
        'remark': _remarkController.text.trim(),
      };

      if (!_isEdit) {
        userData['password'] = _passwordController.text;
      } else {
        userData['userId'] = widget.user!['userId'];
      }

      final response = _isEdit
          ? await _apiService.updateUser(token, userData)
          : await _apiService.addUser(token, userData);

      if (response['code'] == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${_isEdit ? '修改' : '添加'}用户成功')),
          );
          Navigator.of(context).pop(true);
        }
      } else {
        throw Exception(response['msg'] ?? '${_isEdit ? '修改' : '添加'}用户失败');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${_isEdit ? '修改' : '添加'}用户失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? '编辑用户' : '添加用户',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue[600],
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _submitForm,
            child: Text(
              '保存',
              style: TextStyle(
                color: _isLoading ? Colors.white54 : Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // 基本信息
                  _buildSectionTitle('基本信息'),
                  const SizedBox(height: 16),

                  // 用户名
                  TextFormField(
                    controller: _userNameController,
                    enabled: !_isEdit, // 编辑时不允许修改用户名
                    decoration: InputDecoration(
                      labelText: '用户名 *',
                      hintText: '请输入用户名',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return '用户名不能为空';
                      }
                      if (value.trim().length < 2 || value.trim().length > 20) {
                        return '用户名长度必须介于 2 和 20 之间';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // 用户昵称
                  TextFormField(
                    controller: _nickNameController,
                    decoration: InputDecoration(
                      labelText: '用户昵称 *',
                      hintText: '请输入用户昵称',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.badge),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return '用户昵称不能为空';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // 密码（仅新增时显示）
                  if (!_isEdit) ...[
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: '用户密码 *',
                        hintText: '请输入用户密码',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '用户密码不能为空';
                        }
                        if (value.length < 5 || value.length > 20) {
                          return '用户密码长度必须介于 5 和 20 之间';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  // 手机号码
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: '手机号码',
                      hintText: '请输入手机号码',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.phone),
                    ),
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        if (!RegExp(r'^1[3-9]\d{9}$').hasMatch(value)) {
                          return '请输入正确的手机号码';
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // 邮箱
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: '邮箱',
                      hintText: '请输入邮箱地址',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.email),
                    ),
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        if (!RegExp(
                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                        ).hasMatch(value)) {
                          return '请输入正确的邮箱地址';
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // 详细信息
                  _buildSectionTitle('详细信息'),
                  const SizedBox(height: 16),

                  // 性别和状态
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedSex,
                          decoration: InputDecoration(
                            labelText: '性别',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.wc),
                          ),
                          items: _sexOptions.map((option) {
                            return DropdownMenuItem<String>(
                              value: option['value'],
                              child: Text(option['label']!),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedSex = value!;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedStatus,
                          decoration: InputDecoration(
                            labelText: '状态',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.toggle_on),
                          ),
                          items: _statusOptions.map((option) {
                            return DropdownMenuItem<String>(
                              value: option['value'],
                              child: Text(option['label']!),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedStatus = value!;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 归属部门
                  DropdownButtonFormField<int>(
                    value: _selectedDeptId,
                    decoration: InputDecoration(
                      labelText: '归属部门',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.business),
                    ),
                    items: [
                      const DropdownMenuItem<int>(
                        value: null,
                        child: Text('请选择部门'),
                      ),
                      ..._deptOptions.map((dept) {
                        return DropdownMenuItem<int>(
                          value: dept['id'],
                          child: Text(dept['label']),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedDeptId = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // 岗位
                  _buildMultiSelectField(
                    label: '岗位',
                    icon: Icons.work,
                    selectedIds: _selectedPostIds,
                    options: _postOptions,
                    idKey: 'postId',
                    nameKey: 'postName',
                    onChanged: (ids) {
                      setState(() {
                        _selectedPostIds = ids;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // 角色
                  _buildMultiSelectField(
                    label: '角色',
                    icon: Icons.security,
                    selectedIds: _selectedRoleIds,
                    options: _roleOptions,
                    idKey: 'roleId',
                    nameKey: 'roleName',
                    onChanged: (ids) {
                      setState(() {
                        _selectedRoleIds = ids;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // 备注
                  TextFormField(
                    controller: _remarkController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: '备注',
                      hintText: '请输入备注信息',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.note),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.blue[600],
      ),
    );
  }

  Widget _buildMultiSelectField({
    required String label,
    required IconData icon,
    required List<int> selectedIds,
    required List<Map<String, dynamic>> options,
    required String idKey,
    required String nameKey,
    required Function(List<int>) onChanged,
  }) {
    final selectedNames = options
        .where((option) => selectedIds.contains(option[idKey]))
        .map((option) => option[nameKey])
        .join(', ');

    return InkWell(
      onTap: () => _showMultiSelectDialog(
        title: '选择$label',
        selectedIds: selectedIds,
        options: options,
        idKey: idKey,
        nameKey: nameKey,
        onChanged: onChanged,
      ),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          prefixIcon: Icon(icon),
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        child: Text(
          selectedNames.isEmpty ? '请选择$label' : selectedNames,
          style: TextStyle(
            color: selectedNames.isEmpty ? Colors.grey[600] : Colors.black87,
          ),
        ),
      ),
    );
  }

  void _showMultiSelectDialog({
    required String title,
    required List<int> selectedIds,
    required List<Map<String, dynamic>> options,
    required String idKey,
    required String nameKey,
    required Function(List<int>) onChanged,
  }) {
    List<int> tempSelectedIds = List.from(selectedIds);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                final id = option[idKey];
                final name = option[nameKey];
                final isSelected = tempSelectedIds.contains(id);

                return CheckboxListTile(
                  title: Text(name),
                  value: isSelected,
                  onChanged: (checked) {
                    setState(() {
                      if (checked == true) {
                        tempSelectedIds.add(id);
                      } else {
                        tempSelectedIds.remove(id);
                      }
                    });
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                onChanged(tempSelectedIds);
                Navigator.of(context).pop();
              },
              child: const Text('确定'),
            ),
          ],
        ),
      ),
    );
  }
}
