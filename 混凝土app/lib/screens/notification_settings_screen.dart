import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _smsNotifications = false;
  bool _systemUpdates = true;
  bool _securityAlerts = true;
  bool _workReminders = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  String _notificationTime = '09:00';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final storage = StorageService();
      await storage.init();
      final pushNotifications = await storage.getBool('push_notifications');
      final emailNotifications = await storage.getBool('email_notifications');
      final smsNotifications = await storage.getBool('sms_notifications');
      final systemUpdates = await storage.getBool('system_updates');
      final securityAlerts = await storage.getBool('security_alerts');
      final workReminders = await storage.getBool('work_reminders');
      final soundEnabled = await storage.getBool('sound_enabled');
      final vibrationEnabled = await storage.getBool('vibration_enabled');
      final notificationTime = await storage.getString('notification_time');

      setState(() {
        _pushNotifications = pushNotifications ?? true;
        _emailNotifications = emailNotifications ?? true;
        _smsNotifications = smsNotifications ?? false;
        _systemUpdates = systemUpdates ?? true;
        _securityAlerts = securityAlerts ?? true;
        _workReminders = workReminders ?? true;
        _soundEnabled = soundEnabled ?? true;
        _vibrationEnabled = vibrationEnabled ?? true;
        _notificationTime = notificationTime ?? '09:00';
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载设置失败: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveSettings() async {
    try {
      final storage = StorageService();
      await storage.init();
      await storage.setBool('push_notifications', _pushNotifications);
      await storage.setBool('email_notifications', _emailNotifications);
      await storage.setBool('sms_notifications', _smsNotifications);
      await storage.setBool('system_updates', _systemUpdates);
      await storage.setBool('security_alerts', _securityAlerts);
      await storage.setBool('work_reminders', _workReminders);
      await storage.setBool('sound_enabled', _soundEnabled);
      await storage.setBool('vibration_enabled', _vibrationEnabled);
      await storage.setString('notification_time', _notificationTime);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('设置已保存'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存设置失败: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _selectNotificationTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.parse(_notificationTime.split(':')[0]),
        minute: int.parse(_notificationTime.split(':')[1]),
      ),
    );

    if (picked != null) {
      setState(() {
        _notificationTime =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
      _saveSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('消息通知'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildNotificationTypesCard(),
                const SizedBox(height: 16),
                _buildNotificationContentCard(),
                const SizedBox(height: 16),
                _buildNotificationBehaviorCard(),
                const SizedBox(height: 16),
                _buildNotificationTimeCard(),
              ],
            ),
    );
  }

  Widget _buildNotificationTypesCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '通知方式',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSwitchTile(
              title: '推送通知',
              subtitle: '接收应用推送消息',
              value: _pushNotifications,
              onChanged: (value) {
                setState(() {
                  _pushNotifications = value;
                });
                _saveSettings();
              },
              icon: Icons.notifications_outlined,
            ),
            _buildSwitchTile(
              title: '邮件通知',
              subtitle: '接收邮件提醒',
              value: _emailNotifications,
              onChanged: (value) {
                setState(() {
                  _emailNotifications = value;
                });
                _saveSettings();
              },
              icon: Icons.email_outlined,
            ),
            _buildSwitchTile(
              title: '短信通知',
              subtitle: '接收短信提醒',
              value: _smsNotifications,
              onChanged: (value) {
                setState(() {
                  _smsNotifications = value;
                });
                _saveSettings();
              },
              icon: Icons.sms_outlined,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationContentCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '通知内容',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSwitchTile(
              title: '系统更新',
              subtitle: '应用更新和系统公告',
              value: _systemUpdates,
              onChanged: (value) {
                setState(() {
                  _systemUpdates = value;
                });
                _saveSettings();
              },
              icon: Icons.system_update_outlined,
            ),
            _buildSwitchTile(
              title: '安全提醒',
              subtitle: '账户安全相关通知',
              value: _securityAlerts,
              onChanged: (value) {
                setState(() {
                  _securityAlerts = value;
                });
                _saveSettings();
              },
              icon: Icons.security_outlined,
            ),
            _buildSwitchTile(
              title: '工作提醒',
              subtitle: '任务和工作相关通知',
              value: _workReminders,
              onChanged: (value) {
                setState(() {
                  _workReminders = value;
                });
                _saveSettings();
              },
              icon: Icons.work_outline,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationBehaviorCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '通知行为',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSwitchTile(
              title: '声音提醒',
              subtitle: '播放通知声音',
              value: _soundEnabled,
              onChanged: (value) {
                setState(() {
                  _soundEnabled = value;
                });
                _saveSettings();
              },
              icon: Icons.volume_up_outlined,
            ),
            _buildSwitchTile(
              title: '震动提醒',
              subtitle: '设备震动提醒',
              value: _vibrationEnabled,
              onChanged: (value) {
                setState(() {
                  _vibrationEnabled = value;
                });
                _saveSettings();
              },
              icon: Icons.vibration_outlined,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationTimeCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '通知时间',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.access_time_outlined),
              title: const Text('免打扰时间'),
              subtitle: Text('每日 $_notificationTime 后接收通知'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _selectNotificationTime,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue,
      ),
      contentPadding: EdgeInsets.zero,
    );
  }
}
