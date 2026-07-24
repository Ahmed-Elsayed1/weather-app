import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';

class CitySearchForm extends StatelessWidget {
  const CitySearchForm({
    required this.controller,
    required this.label,
    required this.hint,
    required this.buttonLabel,
    required this.isLoading,
    required this.loadingQuery,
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
  final String? loadingQuery;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final normalizedInput = value.text.trim();
        final isDuplicateRequest = isLoading &&
            normalizedInput.isNotEmpty &&
            normalizedInput == loadingQuery;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              textField: true,
              label: label,
              child: TextField(
                key: const Key('city_search_field'),
                controller: controller,
                textInputAction: TextInputAction.search,
                autocorrect: false,
                decoration: InputDecoration(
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
                onSubmitted: isDuplicateRequest ? null : onSubmitted,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(
              key: const Key('weather_search_button'),
              onPressed: isDuplicateRequest ? null : onSearch,
              child: Text(buttonLabel),
            ),
          ],
        );
      },
    );
  }
}
