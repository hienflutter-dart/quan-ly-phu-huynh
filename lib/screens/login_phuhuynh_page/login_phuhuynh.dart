
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/error.dart';
import '../ChildTabsPage.dart';
import '../add_tre_em/add_tre_em_page.dart';
import '../camera/qr_code.dart';


class LoginParentPage extends StatefulWidget {
  const LoginParentPage({super.key});

  @override
  State<LoginParentPage> createState() => _LoginParentPageState();
}

class _LoginParentPageState extends State<LoginParentPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _obscure = true;
  bool _rememberMe = true;

  @override
  void initState() {
    super.initState();
    // load username đã lưu (nếu có)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      final savedUser = await auth.getSavedUsername();
      if (!mounted) return;
      if (savedUser != null && savedUser.isNotEmpty) {
        _usernameCtrl.text = savedUser;
      }
    });
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Ẩn bàn phím
    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();

    // Chặn spam khi đang loading
    if (auth.loading) return;

    final ok = await auth.login(
      username: _usernameCtrl.text.trim(),
      password: _passwordCtrl.text,
      rememberMe: _rememberMe,
    );

    if (!mounted) return;

    if (!ok) {
      // Ưu tiên message chi tiết từ server (400/404…)
      final msg = 'Đăng nhập thất bại';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }

    // Dựng danh sách ChildBrief từ dữ liệu trong provider
    final ids = auth.treEmIds;             // List<int>
    final map = auth.lopByTre;             // Map<int, int?>

    final children = <ChildBrief>[
      for (final id in ids)
        if (map[id] != null) ChildBrief(idTreEm: id, idLop: map[id]!)
    ];

    if (children.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tài khoản chưa có trẻ nào được liên kết.')),
      );
      return;
    }

    // Chọn bé đầu tiên làm initial
    final initial = children.first;

    // Điều hướng thẳng sang ChildTabsPage, xoá history
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => ChildTabsPage(
          initial: initial,
          allChildren: children,
        ),
      ),
          (route) => false,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đăng nhập thành công')),
    );
  }


  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.grey[100],
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            elevation: 3,
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 8),
                      Icon(Icons.family_restroom, size: 56, color: Colors.pink[300]),
                      const SizedBox(height: 12),
                      Text(
                        'Đăng nhập phụ huynh',
                        style: GoogleFonts.fredoka(fontSize: 24, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 24),

                      // Tên tài khoản
                      TextFormField(
                        controller: _usernameCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Tên tài khoản',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Vui lòng nhập tên tài khoản' : null,
                      ),
                      const SizedBox(height: 14),

                      // Mật khẩu
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          labelText: 'Mật khẩu',
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) => (v == null || v.isEmpty) ? 'Vui lòng nhập mật khẩu' : null,
                        onFieldSubmitted: (_) => _submit(),
                      ),

                      const SizedBox(height: 8),
                      if (auth.errorMessage != null) ...[
                        const SizedBox(height: 4),
                        AppErrorWidget(
                          onRetry: _submit,
                        ),
                      ],

                      const SizedBox(height: 12),

                      // Nút đăng nhập
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.pink[300],
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: auth.loading ? null : _submit,
                          child: auth.loading
                              ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                              : const Text('Đăng nhập', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.qr_code_scanner),
                          label: const Text('Đăng nhập bằng QR'),
                          onPressed: auth.loading
                              ? null
                              : () async {
                            final qr = await Navigator.push<String>(
                              context,
                              MaterialPageRoute(builder: (_) => const QrLoginPage()),
                            );

                            if (qr == null) return;

                            try {
                              // QR dạng "username|password"
                              final parts = qr.split('|');
                              if (parts.length != 2) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('QR không hợp lệ')),
                                );
                                return;
                              }

                              final user = parts[0].trim();
                              final pass = parts[1].trim();

                              if (user.isEmpty || pass.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('QR thiếu tài khoản hoặc mật khẩu')),
                                );
                                return;
                              }

                              // Gán vào ô nhập để người dùng thấy
                              _usernameCtrl.text = user;
                              _passwordCtrl.text = pass;

                              // Tự động gọi đăng nhập
                              await _submit();
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('QR lỗi: $e')),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: auth.loading
                            ? null
                            : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AddTreEmPage1(),
                            ),
                          );
                        },
                        child: const Text("Đăng kí cho trẻ"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
