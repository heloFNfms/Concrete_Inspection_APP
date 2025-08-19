import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class UserInfoScreen extends StatefulWidget {
  const UserInfoScreen({super.key});

  @override
  State<UserInfoScreen> createState() => _UserInfoScreenState();
}

class _UserInfoScreenState extends State<UserInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nickNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  String _selectedSex = '0'; // 0: 男, 1: 女
  bool _isLoading = false;
  Map<String, dynamic>? _userProfile;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _nickNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final token = _getToken();
      if (token == null) {
        throw Exception('未找到认证令牌');
      }

      final response = await ApiService().getUserProfile(token);
      if (response['code'] == 200) {
        setState(() {
          _userProfile = response['data'];
          _nickNameController.text = _userProfile?['nickName'] ?? '';
          _phoneController.text = _userProfile?['phonenumber'] ?? '';
          _emailController.text = _userProfile?['email'] ?? '';
          _selectedSex = _userProfile?['sex'] ?? '0';
        });
      } else {
        throw Exception(response['msg'] ?? '获取用户信息失败');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载用户信息失败: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String? _getToken() {
    return Provider.of<AuthProvider>(context, listen: false).token;
  }

  Future<void> _saveUserInfo() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final token = _getToken();
      if (token == null) {
        throw Exception('未找到认证令牌');
      }

      final userData = {
        'nickName': _nickNameController.text.trim(),
        'phonenumber': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'sex': _selectedSex,
      };

      final response = await ApiService().updateUserProfile(token, userData);
      if (response['code'] == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('保存成功'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(true); // 返回true表示数据已更新
        }
      } else {
        throw Exception(response['msg'] ?? '保存失败');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('个人信息'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveUserInfo,
            child: const Text('保存', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoCard(),
                    const SizedBox(height: 20),
                    _buildFormCard(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '基本信息',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (_userProfile != null) _buildReadOnlyInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildReadOnlyInfo() {
    return Column(
      children: [
        _buildInfoRow('用户名称', _userProfile!['userName'] ?? ''),
        const Divider(),
        _buildInfoRow('所属部门', _userProfile!['dept']?['deptName'] ?? ''),
        const Divider(),
        _buildInfoRow('手机号码', _userProfile!['phonenumber'] ?? ''),
        const Divider(),
        _buildInfoRow('用户邮箱', _userProfile!['email'] ?? ''),
        const Divider(),
        _buildInfoRow('创建日期', _userProfile!['createTime'] ?? ''),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '可编辑信息',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildNickNameField(),
            const SizedBox(height: 16),
            _buildPhoneField(),
            const SizedBox(height: 16),
            _buildEmailField(),
            const SizedBox(height: 16),
            _buildSexField(),
          ],
        ),
      ),
    );
  }

  Widget _buildNickNameField() {
    return TextFormField(
      controller: _nickNameController,
      decoration: const InputDecoration(
        labelText: '用户昵称',
        hintText: '请输入用户昵称',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person_outline),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '请输入用户昵称';
        }
        if (value.trim().length > 30) {
          return '用户昵称不能超过30个字符';
        }
        return null;
      },
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: _phoneController,
      decoration: const InputDecoration(
        labelText: '手机号码',
        hintText: '请输入手机号码',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.phone_outlined),
      ),
      keyboardType: TextInputType.phone,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '请输入手机号码';
        }
        if (!RegExp(r'^1[3-9]\d{9}$').hasMatch(value.trim())) {
          return '请输入正确的手机号码';
        }
        return null;
      },
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      decoration: const InputDecoration(
        labelText: '邮箱地址',
        hintText: '请输入邮箱地址',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.email_outlined),
      ),
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '请输入邮箱地址';
        }
        if (!RegExp(
          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
        ).hasMatch(value.trim())) {
          return '请输入正确的邮箱地址';
        }
        return null;
      },
    );
  }

  Widget _buildSexField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '性别',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: RadioListTile<String>(
                title: const Text('男'),
                value: '0',
                groupValue: _selectedSex,
                onChanged: (value) {
                  setState(() {
                    _selectedSex = value!;
                  });
                },
              ),
            ),
            Expanded(
              child: RadioListTile<String>(
                title: const Text('女'),
                value: '1',
                groupValue: _selectedSex,
                onChanged: (value) {
                  setState(() {
                    _selectedSex = value!;
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
