import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/phone_auth_bloc.dart';
import '../../domain/entities/user_entity.dart';


class PhoneAuthPage extends StatefulWidget {
  @override
  _PhoneAuthPageState createState() => _PhoneAuthPageState();
}

class _PhoneAuthPageState extends State<PhoneAuthPage> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  String? _verificationId;
  bool _codeSent = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Phone Authentication")),
      body: BlocListener<PhoneAuthBloc, PhoneAuthState>(
        listener: (context, state) {
          if (state is OTPSentState) {
            setState(() {
              _verificationId = state.verificationId;
              _codeSent = true;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("OTP sent successfully!")),
            );
          } else if (state is PhoneAuthVerified) {
            _showSuccessDialog(context, state.user);
          } else if (state is PhoneAuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!_codeSent) _buildPhoneInput(context),
              if (_codeSent) _buildOTPInput(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneInput(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: phoneController,
          decoration: InputDecoration(
            labelText: "Enter phone number (e.g., +14155552671)",
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.phone,
        ),
        SizedBox(height: 20),
        BlocBuilder<PhoneAuthBloc, PhoneAuthState>(
          builder: (context, state) {
            return ElevatedButton(
              onPressed: state is PhoneAuthLoading ? null : () {
                String phoneNumber = phoneController.text.trim();
                if (!phoneNumber.startsWith('+')) {
                  phoneNumber = '+91$phoneNumber';
                }
                context.read<PhoneAuthBloc>().add(
                  SendOTPEvent(phoneNumber: phoneNumber),
                );
              },
              child: state is PhoneAuthLoading
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text("Send OTP"),
            );
          },
        ),
      ],
    );
  }

  Widget _buildOTPInput(BuildContext context) {
    return Column(
      children: [
        Text(
          "Enter OTP",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        TextField(
          controller: otpController,
          decoration: InputDecoration(
            labelText: "Enter OTP",
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        SizedBox(height: 20),
        BlocBuilder<PhoneAuthBloc, PhoneAuthState>(
          builder: (context, state) {
            return ElevatedButton(
              onPressed: state is PhoneAuthLoading ? null : () {
                if (_verificationId != null) {
                  context.read<PhoneAuthBloc>().add(
                    VerifyOTPEvent(
                      verificationId: _verificationId!,
                      smsCode: otpController.text,
                    ),
                  );
                }
              },
              child: state is PhoneAuthLoading
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text("Verify OTP"),
            );
          },
        ),
      ],
    );
  }

  void _showSuccessDialog(BuildContext context, UserEntity user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Success!"),
        content: Text("Welcome ${user.phoneNumber}!"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Navigate to chat screen
            },
            child: Text("Continue to Chat"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }
}