import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../widgets/autofill_text_field.dart';
import '../controllers/address_form_controller.dart';

class AddressFormView extends GetView<AddressFormController> {
  const AddressFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(title: const Text('Address Form')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Address type chips
              _SectionCard(
                title: 'Address Type',
                children: [
                  Obx(() => Wrap(
                        spacing: 8,
                        children: controller.addressTypes.map((type) {
                          final selected =
                              controller.selectedAddressType.value == type;
                          return ChoiceChip(
                            label: Text(type[0].toUpperCase() + type.substring(1)),
                            selected: selected,
                            onSelected: (_) =>
                                controller.selectAddressType(type),
                            selectedColor: const Color(0xFF1565C0),
                            labelStyle: TextStyle(
                              color:
                                  selected ? Colors.white : Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          );
                        }).toList(),
                      )),
                ],
              ),
              const SizedBox(height: 14),

              _SectionCard(
                title: 'Street Address',
                children: [
                  TextFormField(
                    controller: controller.addressLine1Controller,
                    focusNode: controller.addressLine1Focus,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Address Line 1',
                      hintText: 'House/Flat no., Street name',
                      prefixIcon: Icon(Icons.home_outlined, size: 20),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                    onFieldSubmitted: (_) =>
                        controller.addressLine2Focus.requestFocus(),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: controller.addressLine2Controller,
                    focusNode: controller.addressLine2Focus,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Address Line 2 (Optional)',
                      hintText: 'Landmark, Area',
                      prefixIcon: Icon(Icons.home_outlined, size: 20),
                    ),
                    onFieldSubmitted: (_) =>
                        controller.cityFocus.requestFocus(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: AutofillTextField(
                          controller: controller.cityController,
                          label: 'City',
                          icon: Icons.location_city_outlined,
                          focusNode: controller.cityFocus,
                          nextFocusNode: controller.stateFocus,
                          textInputAction: TextInputAction.next,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: controller.postalCodeController,
                          focusNode: controller.postalFocus,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Postal Code',
                            hintText: '143001',
                            prefixIcon: Icon(Icons.pin_outlined, size: 20),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Required';
                            if (v.length < 6) return 'Invalid';
                            return null;
                          },
                          onFieldSubmitted: (_) =>
                              controller.stateFocus.requestFocus(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AutofillTextField(
                          controller: controller.stateController,
                          label: 'State',
                          icon: Icons.map_outlined,
                          focusNode: controller.stateFocus,
                          nextFocusNode: controller.countryFocus,
                          textInputAction: TextInputAction.next,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AutofillTextField(
                          controller: controller.countryController,
                          label: 'Country',
                          icon: Icons.flag_outlined,
                          focusNode: controller.countryFocus,
                          textInputAction: TextInputAction.done,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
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
                              : controller.saveForm,
                          icon: controller.isSaving.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.save_outlined, size: 18),
                          label: Text(controller.isSaving.value
                              ? 'Saving...'
                              : 'Save Address'),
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
          Text(title.toUpperCase(),
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade500,
                  letterSpacing: 0.8)),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}
