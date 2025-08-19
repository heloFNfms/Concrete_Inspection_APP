import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../widgets/multi_select_widget.dart';

class RoleFormScreen extends StatefulWidget {
  final Map<String, dynamic>? role;

  const RoleFormScreen({super.key, this.role});

  @override
  State<RoleFormScreen> createState() => _RoleFormScreenState();
}

class _RoleFormScreenState extends State<RoleFormScreen> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();

  // 表单控制器
  final TextEditingController _roleNameController = TextEditingController();
  final TextEditingController _roleKeyController = TextEditingController();
  final TextEditingController _roleSortController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();

  // 表单数据
  String _selectedStatus = '0';
  String _selectedDataScope = '1';
  List<int> _selectedMenuIds = [];
  List<int> _selectedDeptIds = [];

  // 选项数据
  List<Map<String, dynamic>> _menuOptions = [];
  List<Map<String, dynamic>> _deptOptions = [];

  // 状态
  bool _isLoading = false;
  bool _isSubmitting = false;

  // 数据权限选项
  final List<Map<String, String>> _dataScopeOptions = [
    {'value': '1', 'label': '全部数据权限'},
    {'value': '2', 'label': '自定数据权限'},
    {'value': '3', 'label': '本部门数据权限'},
    {'value': '4', 'label': '本部门及以下数据权限'},
    {'value': '5', 'label': '仅本人数据权限'},
  ];

  // 状态选项
  final List<Map<String, String>> _statusOptions = [
    {'value': '0', 'label': '正常'},
    {'value': '1', 'label': '停用'},
  ];

  @override
  void initState() {
    super.initState();
    _initializeForm();
    _loadFormData();
  }

  @override
  void dispose() {
    _roleNameController.dispose();
    _roleKeyController.dispose();
    _roleSortController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  // 初始化表单
  void _initializeForm() {
    if (widget.role != null) {
      final role = widget.role!;
      _roleNameController.text = role['roleName'] ?? '';
      _roleKeyController.text = role['roleKey'] ?? '';
      _roleSortController.text = role['roleSort']?.toString() ?? '0';
      _remarkController.text = role['remark'] ?? '';
      _selectedStatus = role['status'] ?? '0';
      _selectedDataScope = role['dataScope'] ?? '1';

      // 处理菜单权限
      if (role['menuIds'] != null) {
        _selectedMenuIds = List<int>.from(role['menuIds']);
      }

      // 处理部门权限（自定数据权限时）
      if (role['deptIds'] != null) {
        _selectedDeptIds = List<int>.from(role['deptIds']);
      }
    } else {
      _roleSortController.text = '0';
    }
  }

  // 加载表单数据
  Future<void> _loadFormData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final token = await StorageService().getString('auth_token');
      if (token == null) {
        throw Exception('未找到登录令牌');
      }

      // 并行加载菜单和部门数据
      final results = await Future.wait([
        _apiService.getMenuTree(token),
        _apiService.getDeptTree(token),
      ]);

      final menuResponse = results[0];
      final deptResponse = results[1];

      if (menuResponse['code'] == 200) {
        setState(() {
          _menuOptions = _flattenMenuTree(
            List<Map<String, dynamic>>.from(menuResponse['data'] ?? []),
          );
        });
      }

      if (deptResponse['code'] == 200) {
        setState(() {
          _deptOptions = _flattenDeptTree(
            List<Map<String, dynamic>>.from(deptResponse['data'] ?? []),
          );
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载数据失败: $e')));
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // 扁平化菜单树
  List<Map<String, dynamic>> _flattenMenuTree(
    List<Map<String, dynamic>> menuTree, [
    String prefix = '',
  ]) {
    List<Map<String, dynamic>> result = [];

    for (var menu in menuTree) {
      final menuName = '$prefix${menu['label'] ?? menu['menuName'] ?? ''}';
      result.add({
        'menuId': menu['id'] ?? menu['menuId'],
        'menuName': menuName,
        'menuType': menu['menuType'],
      });

      if (menu['children'] != null && menu['children'].isNotEmpty) {
        result.addAll(
          _flattenMenuTree(
            List<Map<String, dynamic>>.from(menu['children']),
            '$menuName - ',
          ),
        );
      }
    }

    return result;
  }

  // 扁平化部门树
  List<Map<String, dynamic>> _flattenDeptTree(
    List<Map<String, dynamic>> deptTree, [
    String prefix = '',
  ]) {
    List<Map<String, dynamic>> result = [];

    for (var dept in deptTree) {
      final deptName = '$prefix${dept['label'] ?? dept['deptName'] ?? ''}';
      result.add({
        'deptId': dept['id'] ?? dept['deptId'],
        'deptName': deptName,
      });

      if (dept['children'] != null && dept['children'].isNotEmpty) {
        result.addAll(
          _flattenDeptTree(
            List<Map<String, dynamic>>.from(dept['children']),
            '$deptName - ',
          ),
        );
      }
    }

    return result;
  }

  // 提交表单
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final token = await StorageService().getString('auth_token');
      if (token == null) {
        throw Exception('未找到登录令牌');
      }

      final roleData = {
        'roleName': _roleNameController.text.trim(),
        'roleKey': _roleKeyController.text.trim(),
        'roleSort': int.tryParse(_roleSortController.text) ?? 0,
        'status': _selectedStatus,
        'dataScope': _selectedDataScope,
        'remark': _remarkController.text.trim(),
        'menuIds': _selectedMenuIds,
        'deptIds': _selectedDataScope == '2' ? _selectedDeptIds : [],
      };

      final response = widget.role != null
          ? await _apiService.updateRole(
              token,
              widget.role!['roleId'],
              roleData,
            )
          : await _apiService.addRole(token, roleData);

      if (response['code'] == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(widget.role != null ? '更新成功' : '添加成功')),
          );
          Navigator.of(context).pop(true);
        }
      } else {
        throw Exception(response['msg'] ?? '操作失败');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('操作失败: $e')));
      }
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.role != null ? '编辑角色' : '添加角色',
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
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.blue[50]!, Colors.white],
                ),
              ),
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildBasicInfoCard(),
                    const SizedBox(height: 16),
                    _buildPermissionCard(),
                    const SizedBox(height: 16),
                    _buildDataScopeCard(),
                    const SizedBox(height: 24),
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
    );
  }

  // 构建基本信息卡片
  Widget _buildBasicInfoCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '基本信息',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // 角色名称
            TextFormField(
              controller: _roleNameController,
              decoration: const InputDecoration(
                labelText: '角色名称',
                hintText: '请输入角色名称',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '请输入角色名称';
                }
                if (value.trim().length > 30) {
                  return '角色名称不能超过30个字符';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            // 权限字符
            TextFormField(
              controller: _roleKeyController,
              decoration: const InputDecoration(
                labelText: '权限字符',
                hintText: '请输入权限字符',
                border: OutlineInputBorder(),
                helperText:
                    '控制器中定义的权限字符，如：@PreAuthorize("@ss.hasRole("admin")")中的admin',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '请输入权限字符';
                }
                if (value.trim().length > 100) {
                  return '权限字符不能超过100个字符';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            // 显示顺序和状态
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _roleSortController,
                    decoration: const InputDecoration(
                      labelText: '显示顺序',
                      hintText: '请输入显示顺序',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        final sort = int.tryParse(value);
                        if (sort == null || sort < 0) {
                          return '请输入有效的数字';
                        }
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    decoration: const InputDecoration(
                      labelText: '状态',
                      border: OutlineInputBorder(),
                    ),
                    items: _statusOptions.map((option) {
                      return DropdownMenuItem(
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
            // 备注
            TextFormField(
              controller: _remarkController,
              decoration: const InputDecoration(
                labelText: '备注',
                hintText: '请输入备注信息',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: (value) {
                if (value != null && value.length > 500) {
                  return '备注不能超过500个字符';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  // 构建权限配置卡片
  Widget _buildPermissionCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '菜单权限',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            MultiSelectWidget(
              label: '菜单权限',
              hint: '请选择菜单权限',
              selectedIds: _selectedMenuIds,
              options: _menuOptions,
              idKey: 'menuId',
              nameKey: 'menuName',
              onChanged: (ids) {
                setState(() {
                  _selectedMenuIds = ids;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  // 构建数据权限卡片
  Widget _buildDataScopeCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '数据权限',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedDataScope,
              decoration: const InputDecoration(
                labelText: '数据权限',
                border: OutlineInputBorder(),
              ),
              items: _dataScopeOptions.map((option) {
                return DropdownMenuItem(
                  value: option['value'],
                  child: Text(option['label']!),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedDataScope = value!;
                  if (value != '2') {
                    _selectedDeptIds.clear();
                  }
                });
              },
            ),
            if (_selectedDataScope == '2') ...[
              const SizedBox(height: 16),
              MultiSelectWidget(
                label: '数据权限',
                hint: '请选择部门数据权限',
                selectedIds: _selectedDeptIds,
                options: _deptOptions,
                idKey: 'deptId',
                nameKey: 'deptName',
                onChanged: (ids) {
                  setState(() {
                    _selectedDeptIds = ids;
                  });
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  // 构建提交按钮
  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                widget.role != null ? '更新角色' : '添加角色',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}
