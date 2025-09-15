import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hotel_system/providers/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDarkMode = false;
  bool _enableNotifications = true;
  bool _enableEmailNotifications = false;
  bool _enableSMSNotifications = false;
  bool _autoBackup = true;
  String _currency = 'USD';
  String _dateFormat = 'MM/dd/yyyy';
  String _timeFormat = '12-hour';
  double _fontSize = 14.0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('dark_mode') ?? false;
      _enableNotifications = prefs.getBool('enable_notifications') ?? true;
      _enableEmailNotifications = prefs.getBool('enable_email_notifications') ?? false;
      _enableSMSNotifications = prefs.getBool('enable_sms_notifications') ?? false;
      _autoBackup = prefs.getBool('auto_backup') ?? true;
      _currency = prefs.getString('currency') ?? 'USD';
      _dateFormat = prefs.getString('date_format') ?? 'MM/dd/yyyy';
      _timeFormat = prefs.getString('time_format') ?? '12-hour';
      _fontSize = prefs.getDouble('font_size') ?? 14.0;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', _isDarkMode);
    await prefs.setBool('enable_notifications', _enableNotifications);
    await prefs.setBool('enable_email_notifications', _enableEmailNotifications);
    await prefs.setBool('enable_sms_notifications', _enableSMSNotifications);
    await prefs.setBool('auto_backup', _autoBackup);
    await prefs.setString('currency', _currency);
    await prefs.setString('date_format', _dateFormat);
    await prefs.setString('time_format', _timeFormat);
    await prefs.setDouble('font_size', _fontSize);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'Customer Management App',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.business_center),
      children: [
        const Text(
          'A comprehensive customer management application built with Flutter. '
              'Manage your customers, track interactions, and grow your business.',
        ),
      ],
    );
  }

  void _exportData() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Export Data'),
          content: const Text('Export all customer data to CSV file?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Implement CSV export logic here
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Data exported successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('Export'),
            ),
          ],
        );
      },
    );
  }

  void _importData() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Import Data'),
          content: const Text(
            'Import customer data from CSV file? This will merge with existing data.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Implement CSV import logic here
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Data imported successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('Import'),
            ),
          ],
        );
      },
    );
  }

  void _resetApp() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reset Application'),
          content: const Text(
            'This will delete all customer data and reset all settings. This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Application reset successfully!'),
                    backgroundColor: Colors.red,
                  ),
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _saveSettings,
            icon: const Icon(Icons.save),
          ),
        ],
      ),
      body: ListView(
        children: [
          // Appearance Section
          _buildSectionHeader('Appearance'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Enable dark theme'),
                  secondary: const Icon(Icons.dark_mode),
                  value: _isDarkMode,
                  onChanged: (value) {
                    themeProvider.toggleTheme(value);
                    setState(() {
                      _isDarkMode = value;
                    });
                  },
                ),
                const Divider(),
                ListTile(
                  title: const Text('Font Size'),
                  subtitle: Text('${_fontSize.toInt()}pt'),
                  leading: const Icon(Icons.text_fields),
                  trailing: SizedBox(
                    width: 150,
                    child: Slider(
                      value: _fontSize,
                      min: 12.0,
                      max: 20.0,
                      divisions: 8,
                      onChanged: (value) {
                        setState(() {
                          _fontSize = value;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Notifications Section
          _buildSectionHeader('Notifications'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Enable Notifications'),
                  subtitle: const Text('Receive app notifications'),
                  secondary: const Icon(Icons.notifications),
                  value: _enableNotifications,
                  onChanged: (value) {
                    setState(() {
                      _enableNotifications = value;
                    });
                  },
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Email Notifications'),
                  subtitle: const Text('Receive notifications via email'),
                  secondary: const Icon(Icons.email),
                  value: _enableEmailNotifications,
                  onChanged: _enableNotifications
                      ? (value) {
                    setState(() {
                      _enableEmailNotifications = value;
                    });
                  }
                      : null,
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('SMS Notifications'),
                  subtitle: const Text('Receive notifications via SMS'),
                  secondary: const Icon(Icons.sms),
                  value: _enableSMSNotifications,
                  onChanged: _enableNotifications
                      ? (value) {
                    setState(() {
                      _enableSMSNotifications = value;
                    });
                  }
                      : null,
                ),
              ],
            ),
          ),

          // Format Settings Section
          _buildSectionHeader('Format Settings'),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Currency'),
                  subtitle: Text(_currency),
                  leading: const Icon(Icons.attach_money),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    _showCurrencyPicker();
                  },
                ),
                const Divider(),
                ListTile(
                  title: const Text('Date Format'),
                  subtitle: Text(_dateFormat),
                  leading: const Icon(Icons.date_range),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    _showDateFormatPicker();
                  },
                ),
                const Divider(),
                ListTile(
                  title: const Text('Time Format'),
                  subtitle: Text(_timeFormat),
                  leading: const Icon(Icons.access_time),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    _showTimeFormatPicker();
                  },
                ),
              ],
            ),
          ),

          // Data Management Section
          _buildSectionHeader('Data Management'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Auto Backup'),
                  subtitle: const Text('Automatically backup data'),
                  secondary: const Icon(Icons.backup),
                  value: _autoBackup,
                  onChanged: (value) {
                    setState(() {
                      _autoBackup = value;
                    });
                  },
                ),
                const Divider(),
                ListTile(
                  title: const Text('Export Data'),
                  subtitle: const Text('Export customer data to CSV'),
                  leading: const Icon(Icons.download),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: _exportData,
                ),
                const Divider(),
                ListTile(
                  title: const Text('Import Data'),
                  subtitle: const Text('Import customer data from CSV'),
                  leading: const Icon(Icons.upload),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: _importData,
                ),
              ],
            ),
          ),

          // Support Section
          _buildSectionHeader('Support'),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Help & FAQ'),
                  subtitle: const Text('Get help and find answers'),
                  leading: const Icon(Icons.help),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // Navigate to help screen
                  },
                ),
                const Divider(),
                ListTile(
                  title: const Text('Contact Support'),
                  subtitle: const Text('Get in touch with our team'),
                  leading: const Icon(Icons.contact_support),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // Navigate to contact support
                  },
                ),
                const Divider(),
                ListTile(
                  title: const Text('About'),
                  subtitle: const Text('App version and information'),
                  leading: const Icon(Icons.info),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: _showAboutDialog,
                ),
              ],
            ),
          ),

          // Danger Zone Section
          _buildSectionHeader('Danger Zone'),
          Card(
            color: Colors.red.shade50,
            child: ListTile(
              title: const Text(
                'Reset Application',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Delete all data and reset settings'),
              leading: const Icon(Icons.warning, color: Colors.red),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.red),
              onTap: _resetApp,
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Theme.of(context).primaryColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showCurrencyPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Currency',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...['USD', 'EUR', 'GBP', 'INR', 'JPY', 'CAD', 'AUD']
                  .map((currency) => ListTile(
                title: Text(currency),
                trailing: _currency == currency
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  setState(() {
                    _currency = currency;
                  });
                  Navigator.pop(context);
                },
              )),
            ],
          ),
        );
      },
    );
  }

  void _showDateFormatPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Date Format',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...['MM/dd/yyyy', 'dd/MM/yyyy', 'yyyy-MM-dd', 'dd-MM-yyyy']
                  .map((format) => ListTile(
                title: Text(format),
                trailing: _dateFormat == format
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  setState(() {
                    _dateFormat = format;
                  });
                  Navigator.pop(context);
                },
              )),
            ],
          ),
        );
      },
    );
  }

  void _showTimeFormatPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Time Format',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...['12-hour', '24-hour']
                  .map((format) => ListTile(
                title: Text(format),
                trailing: _timeFormat == format
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  setState(() {
                    _timeFormat = format;
                  });
                  Navigator.pop(context);
                },
              )),
            ],
          ),
        );
      },
    );
  }
}