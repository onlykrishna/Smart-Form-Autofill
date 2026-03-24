import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../widgets/autofill_text_field.dart';
import '../controllers/contact_form_controller.dart';

class ContactFormView extends GetView<ContactFormController> {
  const ContactFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(title: const Text('Contact Form')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: controller.formKey,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CONTACT DETAILS',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey.shade500,
                            letterSpacing: 0.8)),
                    const SizedBox(height: 16),

                    // Full name with smart split hint
                    AutofillTextField(
                      controller: controller.fullNameController,
                      label: 'Full Name',
                      icon: Icons.person_outline,
                      focusNode: controller.fullNameFocus,
                      nextFocusNode: controller.emailFocus,
                      textInputAction: TextInputAction.next,
                      hint: 'First and last name',
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    Obx(() => controller.nameSplitHint.value.isNotEmpty
                        ? Padding(
                            padding: const EdgeInsets.only(top: 6, left: 4),
                            child: Row(
                              children: [
                                const Icon(Icons.auto_awesome,
                                    size: 12, color: Color(0xFF1565C0)),
                                const SizedBox(width: 4),
                                Text(controller.nameSplitHint.value,
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF1565C0),
                                        fontWeight: FontWeight.w500)),
                              ],
                            ),
                          )
                        : const SizedBox.shrink()),
                    const SizedBox(height: 16),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AutofillTextField(
                            controller: controller.emailController,
                            label: 'Email',
                            icon: Icons.email_outlined,
                            focusNode: controller.emailFocus,
                            nextFocusNode: controller.phoneFocus,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: (v) {
                              if (v == null || v.isEmpty) return null;
                              if (!EmailValidator.validate(v.trim())) {
                                return 'Invalid email';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AutofillTextField(
                            controller: controller.phoneController,
                            label: 'Phone',
                            icon: Icons.phone_outlined,
                            focusNode: controller.phoneFocus,
                            nextFocusNode: controller.websiteFocus,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: controller.websiteController,
                      focusNode: controller.websiteFocus,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Website / LinkedIn',
                        hintText: 'https://...',
                        prefixIcon: Icon(Icons.link, size: 20),
                      ),
                      onFieldSubmitted: (_) =>
                          controller.noteFocus.requestFocus(),
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: controller.noteController,
                      focusNode: controller.noteFocus,
                      maxLines: 3,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Note (Optional)',
                        hintText: 'Any additional notes...',
                        prefixIcon: Icon(Icons.note_outlined, size: 20),
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: controller.clearForm,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Clear'),
                      style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10))),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Obx(() => ElevatedButton.icon(
                          onPressed: controller.isSaving.value
                              ? null
                              : controller.saveContact,
                          icon: controller.isSaving.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.save_outlined, size: 18),
                          label: Text(controller.isSaving.value
                              ? 'Saving...'
                              : 'Save Contact'),
                          style: ElevatedButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14)),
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
