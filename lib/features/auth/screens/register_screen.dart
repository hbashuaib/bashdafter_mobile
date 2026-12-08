import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../models/register_request.dart';
import '../services/auth_service.dart';

import '../../../core/localization/localization_extension.dart';
import '../../../core/widgets/app_form_field_helper.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/navigation/main_navigation_screen.dart';
import '../../../core/utils/api_error_translator.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final shopNameController = TextEditingController();
  final ownerNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  Future<void> register() async {
    if (shopNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.shopNameRequired)));

      return;
    }

    if (ownerNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.ownerNameRequired)));

      return;
    }

    if (emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.emailRequired)));

      return;
    }

    if (usernameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.usernameRequired)));

      return;
    }

    if (passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.passwordRequired)));

      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.passwordsDoNotMatch)));

      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final request = RegisterRequest(
        shopName: shopNameController.text.trim(),
        ownerName: ownerNameController.text.trim(),
        username: usernameController.text.trim(),
        email: emailController.text.trim(),
        phoneNumber: phoneController.text.trim(),
        password: passwordController.text,
      );

      final response = await AuthService().register(request);
      final access = response.data['access'];
      final refresh = response.data['refresh'];
      await TokenStorage.saveTokens(access: access, refresh: refresh);

      final profile = await AuthService().getProfile();

      await TokenStorage.saveProfile(profile);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.accountCreatedSuccessfully)),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        (_) => false,
      );
    } on DioException catch (e) {
      String message = context.l10n.registrationFailed;

      final data = e.response?.data;

      if (data is Map<String, dynamic>) {
        String? errorCode;

        for (final value in data.values) {
          if (value is List && value.isNotEmpty) {
            errorCode = value.first.toString();

            break;
          }
        }

        if (errorCode != null) {
          message = ApiErrorTranslator.translate(context, errorCode);
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.registrationFailed)));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    shopNameController.dispose();
    ownerNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.createFreeAccount)),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              const SizedBox(height: 20),

              Image.asset('assets/images/bashsoft_logo.png', height: 120),

              const SizedBox(height: 30),

              Text(
                context.l10n.createFreeAccount,
                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              TextField(
                controller: shopNameController,
                textInputAction: TextInputAction.next,
                decoration: AppFormFieldHelper.decoration(
                  context: context,
                  label: context.l10n.shopName,
                  required: true,
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: ownerNameController,
                textInputAction: TextInputAction.next,
                decoration: AppFormFieldHelper.decoration(
                  context: context,
                  label: context.l10n.ownerName,
                  required: true,
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: AppFormFieldHelper.decoration(
                  context: context,
                  label: context.l10n.email,
                  required: true,
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: AppFormFieldHelper.decoration(
                  context: context,
                  label: context.l10n.phoneNumber,
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: usernameController,
                textInputAction: TextInputAction.next,
                decoration: AppFormFieldHelper.decoration(
                  context: context,
                  label: context.l10n.username,
                  required: true,
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: passwordController,
                obscureText: obscurePassword,
                textInputAction: TextInputAction.next,
                decoration: AppFormFieldHelper.decoration(
                  context: context,
                  label: context.l10n.password,
                  required: true,

                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword ? Icons.visibility : Icons.visibility_off,
                    ),

                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: confirmPasswordController,
                textInputAction: TextInputAction.done,
                obscureText: obscureConfirmPassword,

                decoration: AppFormFieldHelper.decoration(
                  context: context,
                  label: context.l10n.confirmPassword,
                  required: true,

                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureConfirmPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),

                    onPressed: () {
                      setState(() {
                        obscureConfirmPassword = !obscureConfirmPassword;
                      });
                    },
                  ),
                ),

                onSubmitted: (_) {
                  if (!isLoading) {
                    register();
                  }
                },
              ),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: isLoading ? null : register,

                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(context.l10n.createShop),
              ),

              const SizedBox(height: 16),

              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },

                child: Text(
                  '${context.l10n.alreadyHaveAccount} '
                  '${context.l10n.signIn}',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
