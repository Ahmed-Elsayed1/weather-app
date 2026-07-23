import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';

class CitySearchForm extends StatelessWidget {
  const CitySearchForm({
    required this.controller,
    required this.label,
    required this.hint,
    required this.buttonLabel,
    required this.isLoading,
    required this.onChanged,
    required this.onSubmitted,
    required this.onSearch,
    this.errorText,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String buttonLabel;
  final String? errorText;
  final bool isLoading;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useInlineLayout = constraints.maxWidth >= 560;
        final field = TextField(
          key: const Key('city_search_field'),
          controller: controller,
          textInputAction: TextInputAction.search,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            errorText: errorText,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: onChanged,
          onSubmitted: isLoading ? null : onSubmitted,
        );
        final button = FilledButton(
          key: const Key('weather_search_button'),
          onPressed: isLoading ? null : onSearch,
          child: isLoading
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.search),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(child: Text(buttonLabel)),
                  ],
                ),
        );

        if (!useInlineLayout) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              field,
              const SizedBox(height: AppSpacing.md),
              button,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: field),
            const SizedBox(width: AppSpacing.md),
            SizedBox(width: 144, child: button),
          ],
        );
      },
    );
  }
}
