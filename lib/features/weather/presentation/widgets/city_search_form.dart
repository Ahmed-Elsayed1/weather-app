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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            return TextField(
              key: const Key('city_search_field'),
              controller: controller,
              textInputAction: TextInputAction.search,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: label,
                hintText: hint,
                errorText: errorText,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: value.text.isEmpty
                    ? null
                    : IconButton(
                        key: const Key('city_search_clear_button'),
                        tooltip: MaterialLocalizations.of(context)
                            .deleteButtonTooltip,
                        onPressed: () {
                          controller.clear();
                          onChanged('');
                        },
                        icon: const Icon(Icons.cancel_outlined),
                      ),
              ),
              onChanged: onChanged,
              onSubmitted: isLoading ? null : onSubmitted,
            );
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        FilledButton(
          key: const Key('weather_search_button'),
          onPressed: isLoading ? null : onSearch,
          child: Text(buttonLabel),
        ),
      ],
    );
  }
}
