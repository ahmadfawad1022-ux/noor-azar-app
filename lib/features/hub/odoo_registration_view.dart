import 'package:flutter/material.dart';
import 'odoo_auth_service.dart';

class OdooRegistrationView extends StatefulWidget {
  const OdooRegistrationView({super.key});

  @override
  State<OdooRegistrationView> createState() => _OdooRegistrationViewState();
}

class _OdooRegistrationViewState extends State<OdooRegistrationView> {
  final _form = GlobalKey<FormState>();
  final _auth = OdooAuthService();
  final _name = TextEditingController();
  final _organization = TextEditingController();
  final _email = TextEditingController();
  final _login = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _phone = TextEditingController();
  final _province = TextEditingController();
  final _district = TextEditingController();
  final _message = TextEditingController();
  final _fatherName = TextEditingController();
  final _nid = TextEditingController();
  final _representativeTitle = TextEditingController();
  final _businessLicense = TextEditingController();
  final _institutionalRegistration = TextEditingController();
  final _currentLocation = TextEditingController();
  final _website = TextEditingController();
  String _role = 'buyer';
  bool _busy = false;
  String? _result;

  bool get _needsOrganization =>
      !{'buyer', 'customer'}.contains(_role);

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _result = null;
    });
    try {
      final result = await _auth.register({
        'applicant_name': _name.text.trim(),
        'organization': _organization.text.trim(),
        'role': _role,
        'email': _email.text.trim(),
        'login': _login.text.trim().isEmpty ? _email.text.trim() : _login.text.trim(),
        'password': _password.text,
        'confirm_password': _confirm.text,
        'country_id': 3,
        'phone_code': '+93',
        'phone': _phone.text.trim(),
        'province': _province.text.trim(),
        'district': _district.text.trim(),
        'message': _message.text.trim(),
        'father_name': _fatherName.text.trim(),
        'nid_number': _nid.text.trim(),
        'representative_title': _representativeTitle.text.trim(),
        'business_license_number': _businessLicense.text.trim(),
        'institutional_registration_number': _institutionalRegistration.text.trim(),
        'current_location': _currentLocation.text.trim(),
        'website': _website.text.trim(),
      });
      final message = result['message'];
      setState(() {
        _result = message is String
            ? message
            : 'Registration submitted. Check your email for verification.';
      });
    } on OdooAuthException catch (error) {
      setState(() => _result = error.message);
    } catch (_) {
      setState(() => _result =
          'Registration is not available yet. Please try again later.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _name, _organization, _email, _login, _password, _confirm,
      _phone, _province, _district, _message, _fatherName, _nid,
      _representativeTitle, _businessLicense, _institutionalRegistration,
      _currentLocation, _website,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const burgundy = Color(0xFF641D32);
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text('Create an account'),
        backgroundColor: const Color(0xFFFAF7F2),
        foregroundColor: burgundy,
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Join Noor Azar International Gateway',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: burgundy),
              ),
              const SizedBox(height: 8),
              const Text('Create one account for product discovery, wholesale inquiries and business connections.'),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _role,
                decoration: const InputDecoration(labelText: 'Account type'),
                items: const [
                  DropdownMenuItem(value: 'buyer', child: Text('Buyer')),
                  DropdownMenuItem(value: 'customer', child: Text('Customer')),
                  DropdownMenuItem(value: 'farmer', child: Text('Farmer')),
                  DropdownMenuItem(value: 'producer', child: Text('Producer / Manufacturer')),
                  DropdownMenuItem(value: 'supplier', child: Text('Supplier')),
                  DropdownMenuItem(value: 'wholesaler', child: Text('Wholesaler')),
                  DropdownMenuItem(value: 'cooperative', child: Text('Cooperative')),
                  DropdownMenuItem(value: 'company', child: Text('Company')),
                  DropdownMenuItem(value: 'ngo', child: Text('NGO')),
                  DropdownMenuItem(value: 'ingo', child: Text('INGO')),
                  DropdownMenuItem(value: 'un_agency', child: Text('UN Agency')),
                  DropdownMenuItem(value: 'government', child: Text('Government')),
                  DropdownMenuItem(value: 'university', child: Text('University')),
                  DropdownMenuItem(value: 'school', child: Text('School')),
                ],
                onChanged: _busy ? null : (value) => setState(() => _role = value ?? 'buyer'),
              ),
              const SizedBox(height: 12),
              _field(_name, 'Full name'),
              if (_needsOrganization) ...[
                const SizedBox(height: 12),
                _field(_organization, 'Organization / business name'),
              ],
              const SizedBox(height: 12),
              _field(_email, 'Email address', type: TextInputType.emailAddress),
              const SizedBox(height: 12),
              _field(_login, 'Username (optional)'),
              const SizedBox(height: 12),
              _field(_phone, 'Phone number', type: TextInputType.phone),
              const SizedBox(height: 12),
              _field(_fatherName, 'Father name', required: false),
              const SizedBox(height: 12),
              _field(_nid, 'National ID number', required: false),
              if (_needsOrganization) ...[
                const SizedBox(height: 12),
                _field(_representativeTitle, 'Representative title', required: false),
                const SizedBox(height: 12),
                _field(_businessLicense, 'Business license number', required: false),
                const SizedBox(height: 12),
                _field(_institutionalRegistration, 'Institutional registration number', required: false),
              ],
              const SizedBox(height: 12),
              _field(_currentLocation, 'Current location', required: false),
              const SizedBox(height: 12),
              _field(_website, 'Website (optional)', required: false),
              const SizedBox(height: 12),
              _field(_province, 'Province'),
              const SizedBox(height: 12),
              _field(_district, 'District'),
              const SizedBox(height: 12),
              _field(_password, 'Password', secret: true),
              const SizedBox(height: 12),
              _field(_confirm, 'Confirm password', secret: true,
                  validator: (v) => v != _password.text ? 'Passwords do not match' : null),
              const SizedBox(height: 12),
              _field(_message, 'Tell us about your business (optional)', maxLines: 3, required: false),
              const SizedBox(height: 18),
              if (_result != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(_result!, style: const TextStyle(color: burgundy)),
                ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: burgundy, padding: const EdgeInsets.all(16)),
                onPressed: _busy ? null : _submit,
                child: Text(_busy ? 'Submitting…' : 'Create account'),
              ),
              const SizedBox(height: 12),
              const Text(
                'Email verification is required. Seller and institutional accounts remain pending until Registry Manager approval. Supplier applications are free.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Color(0xFF625B60)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType type = TextInputType.text,
    bool secret = false,
    int maxLines = 1,
    bool required = true,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      obscureText: secret,
      maxLines: secret ? 1 : maxLines,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      validator: validator ?? (value) {
        if (required && (value == null || value.trim().isEmpty)) return 'Required';
        if (label == 'Email address' && value != null &&
            !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())) {
          return 'Enter a valid email';
        }
        if (label == 'Password' && value != null && value.length < 10) {
          return 'Use at least 10 characters';
        }
        return null;
      },
    );
  }
}
