import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_bar_actions.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../domain/address.dart';
import '../state/address_controller.dart';
import '../../auth/state/auth_controller.dart';

class AddressSelectionScreen extends ConsumerStatefulWidget {
  const AddressSelectionScreen({super.key});

  @override
  ConsumerState<AddressSelectionScreen> createState() => _AddressSelectionScreenState();
}

class _AddressSelectionScreenState extends ConsumerState<AddressSelectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  final _nameController = TextEditingController();
  final _line1Controller = TextEditingController();
  final _line2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _regionController = TextEditingController();
  final _postalController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = ref.read(authControllerProvider);
      ref.read(addressControllerProvider.notifier).loadAddresses(userId: authState.user?.id);
    });
  }

  @override
  void dispose() {
    _labelController.dispose();
    _nameController.dispose();
    _line1Controller.dispose();
    _line2Controller.dispose();
    _cityController.dispose();
    _regionController.dispose();
    _postalController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final addressState = ref.watch(addressControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery address'),
        actions: const [WishlistCartActions()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('Choose a saved address', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          if (addressState.addresses.isEmpty)
            const EmptyStateWidget(
              title: 'No saved addresses',
              message: 'Add a new address below to continue checkout.',
            )
          else
            ...addressState.addresses.map((address) {
              final isSelected = addressState.selectedId == address.id;
              return Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: InkWell(
                  onTap: () => ref.read(addressControllerProvider.notifier).select(address.id),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: isSelected ? AppColors.primary : AppColors.textMuted,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(address.label, style: Theme.of(context).textTheme.titleSmall),
                            const SizedBox(height: 4),
                            Text(address.recipientName, style: Theme.of(context).textTheme.bodyLarge),
                            const SizedBox(height: 2),
                            Text(
                              address.fullAddress,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              address.phone,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: AppSpacing.sm),
          CustomButton(
            label: 'Use selected address',
            onPressed: addressState.selectedId == null
                ? null
                : () {
                    if (!mounted) return;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/checkout');
                      }
                    });
                  },
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Add a new address', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _labelController,
                  decoration: const InputDecoration(labelText: 'Label (Home, Work)'),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Add a label.' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Recipient name'),
                  validator: (value) => value == null || value.trim().length < 2 ? 'Add a name.' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _line1Controller,
                  decoration: const InputDecoration(labelText: 'Address line 1'),
                  validator: (value) => value == null || value.trim().length < 4 ? 'Add address line.' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _line2Controller,
                  decoration: const InputDecoration(labelText: 'Address line 2'),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cityController,
                        decoration: const InputDecoration(labelText: 'City'),
                        validator: (value) => value == null || value.trim().isEmpty ? 'Add city.' : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: TextFormField(
                        controller: _regionController,
                        decoration: const InputDecoration(labelText: 'State'),
                        validator: (value) => value == null || value.trim().isEmpty ? 'Add state.' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _postalController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Postal code'),
                        validator: (value) => value == null || value.trim().length < 5 ? 'Add postal code.' : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(labelText: 'Phone'),
                        validator: (value) => value == null || value.trim().length < 8 ? 'Add phone.' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                 CustomButton(
                   label: 'Save new address',
                   isLoading: addressState.isLoading,
                   onPressed: addressState.isLoading
                       ? null
                       : () async {
                           final isValid = _formKey.currentState?.validate() ?? false;
                           if (!isValid) return;

                           final address = Address(
                             id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
                             label: _labelController.text.trim(),
                             recipientName: _nameController.text.trim(),
                             line1: _line1Controller.text.trim(),
                             line2: _line2Controller.text.trim(),
                             city: _cityController.text.trim(),
                             region: _regionController.text.trim(),
                             postalCode: _postalController.text.trim(),
                             phone: _phoneController.text.trim(),
                           );

                           try {
                             // Await the save operation
                             await ref.read(addressControllerProvider.notifier).add(address);

                             if (!mounted) return;

                             // Show success message
                             ScaffoldMessenger.of(context).showSnackBar(
                               SnackBar(
                                 content: Text('${address.label} address saved successfully.'),
                                 backgroundColor: Colors.green,
                               ),
                             );

                             // Clear form fields
                             _labelController.clear();
                             _nameController.clear();
                             _line1Controller.clear();
                             _line2Controller.clear();
                             _cityController.clear();
                             _regionController.clear();
                             _postalController.clear();
                             _phoneController.clear();

                             if (!mounted) return;
                             WidgetsBinding.instance.addPostFrameCallback((_) {
                               if (!mounted) return;
                               if (context.canPop()) {
                                 context.pop();
                               } else {
                                 context.go('/checkout');
                               }
                             });
                           } catch (e) {
                             if (!mounted) return;
                             ScaffoldMessenger.of(context).showSnackBar(
                               SnackBar(
                                 content: Text('Failed to save address: $e'),
                                 backgroundColor: Colors.red,
                               ),
                             );
                           }
                         },
                 ),
              ],
            ),
          ),
           const SizedBox(height: AppSpacing.md),
           Text(
             'Your addresses are securely stored and synced across all your devices.',
             style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
           ),
        ],
      ),
    );
  }
}

