import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../../widgets/autofill_text_field.dart';
import '../controllers/personal_form_controller.dart';

class PersonalFormView extends GetView<PersonalFormController> {
  const PersonalFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final phoneMask = MaskTextInputFormatter(
      mask: '+## ##### #####',
      filter: {'#': RegExp(r'[0-9]')},
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Personal Information'),
        actions: [
          Obx(() => IconButton(
                icon: Icon(
                  controller.autofillEnabled.value
                      ? Icons.auto_awesome
                      : Icons.auto_awesome_outlined,
                ),
                onPressed: controller.toggleAutofill,
                tooltip: controller.autofillEnabled.value
                    ? 'Autofill On — Tap to disable'
                    : 'Autofill Off — Tap to enable',
              )),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionCard(
                title: 'Basic Details',
                children: [
                  // First + Last name row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AutofillTextField(
                          controller: controller.firstNameController,
                          label: 'First Name',
                          icon: Icons.person_outline,
                          focusNode: controller.firstNameFocus,
                          nextFocusNode: controller.lastNameFocus,
                          textInputAction: TextInputAction.next,
                          onSuggestionSelected: (v) => controller
                              .onFieldSuggestionSelected('first_name', v),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Required';
                            }
                            if (v.trim().length < 2) return 'Too short';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AutofillTextField(
                          controller: controller.lastNameController,
                          label: 'Last Name',
                          icon: Icons.person_outline,
                          focusNode: controller.lastNameFocus,
                          nextFocusNode: controller.emailFocus,
                          textInputAction: TextInputAction.next,
                          onSuggestionSelected: (v) => controller
                              .onFieldSuggestionSelected('last_name', v),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Required';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Email
                  AutofillTextField(
                    controller: controller.emailController,
                    label: 'Email Address',
                    icon: Icons.email_outlined,
                    focusNode: controller.emailFocus,
                    nextFocusNode: controller.phoneFocus,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    hint: 'you@example.com',
                    onSuggestionSelected: (v) =>
                        controller.onFieldSuggestionSelected('email', v),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Required';
                      if (!EmailValidator.validate(v.trim())) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Phone
                  AutofillTextField(
                    controller: controller.phoneController,
                    label: 'Phone Number',
                    icon: Icons.phone_outlined,
                    focusNode: controller.phoneFocus,
                    nextFocusNode: controller.dobFocus,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    hint: '+91 98765 43210',
                    onSuggestionSelected: (v) =>
                        controller.onFieldSuggestionSelected('phone', v),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final digits = v.replaceAll(RegExp(r'\D'), '');
                      if (digits.length < 10) {
                        return 'Enter a valid phone number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Date of birth
                  TextFormField(
                    controller: controller.dobController,
                    focusNode: controller.dobFocus,
                    textInputAction: TextInputAction.next,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      _DateInputFormatter(),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Date of Birth',
                      hintText: 'DD/MM/YYYY',
                      prefixIcon:
                          Icon(Icons.cake_outlined, size: 20),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return null;
                      if (v.length < 10) return 'Enter full date (DD/MM/YYYY)';
                      return null;
                    },
                    onFieldSubmitted: (_) =>
                        controller.occupationFocus.requestFocus(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _SectionCard(
                title: 'Professional Details',
                children: [
                  AutofillTextField(
                    controller: controller.occupationController,
                    label: 'Occupation',
                    icon: Icons.work_outline,
                    focusNode: controller.occupationFocus,
                    nextFocusNode: controller.orgFocus,
                    textInputAction: TextInputAction.next,
                    hint: 'e.g. Software Engineer',
                    onSuggestionSelected: (v) =>
                        controller.onFieldSuggestionSelected('occupation', v),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: controller.orgController,
                    focusNode: controller.orgFocus,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Organization',
                      hintText: 'Company / Institution',
                      prefixIcon:
                          Icon(Icons.business_outlined, size: 20),
                    ),
                    onFieldSubmitted: (_) => controller.saveForm(),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: controller.clearForm,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Clear'),
                      style: OutlinedButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Obx(() => ElevatedButton.icon(
                          onPressed: controller.isSaving.value
                              ? null
                              : controller.saveForm,
                          icon: controller.isSaving.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_outlined, size: 18),
                          label: Text(controller.isSaving.value
                              ? 'Saving...'
                              : 'Save to Database'),
                          style: ElevatedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                          ),
                        )),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade500,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

/// Auto-inserts slashes: 01/01/1990
class _DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    if (newValue.selection.baseOffset == 0) return newValue;
    String trimmed = text.replaceAll('/', '');
    final buffer = StringBuffer();
    for (int i = 0; i < trimmed.length; i++) {
      buffer.write(trimmed[i]);
      if ((i == 1 || i == 3) && i != trimmed.length - 1) buffer.write('/');
    }
    final formatted = buffer.toString();
    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
