import 'package:flutter/material.dart';
import 'package:clever/core/constants/regions_data.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/core/theme/clever/clever_colors.dart';
import 'package:clever/core/theme/clever/clever_dimensions.dart';
import 'package:clever/core/theme/clever/clever_typography.dart';

class LocationPicker extends StatefulWidget {
  final TextEditingController controller;

  const LocationPicker({super.key, required this.controller});

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return Autocomplete<Map<String, String>>(
              optionsBuilder: (TextEditingValue textEditingValue) {
                if (textEditingValue.text == '')
                  return const Iterable<Map<String, String>>.empty();
                return kIndonesianRegions.where((option) {
                  final label = option['label']!.toLowerCase();
                  final input = textEditingValue.text.toLowerCase();
                  return label.contains(input);
                });
              },
              displayStringForOption: (option) => option['label']!,
              onSelected: (selection) {
                widget.controller.text = selection['label']!;
              },

              fieldViewBuilder:
                  (
                    context,
                    fieldTextEditingController,
                    focusNode,
                    onFieldSubmitted,
                  ) {
                    if (widget.controller.text.isNotEmpty &&
                        fieldTextEditingController.text.isEmpty) {
                      fieldTextEditingController.text = widget.controller.text;
                    }

                    return TextField(
                      controller: fieldTextEditingController,
                      focusNode: focusNode,
                      style: CleverTypography.body.copyWith(
                        color: CleverColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)!.locationHint,
                        hintStyle: CleverTypography.body.copyWith(
                          color: CleverColors.textSecondary.withValues(
                            alpha: 0.55,
                          ),
                        ),
                        prefixIcon: const Icon(
                          Icons.location_on,
                          size: 22,
                          color: CleverColors.surfaceInverse,
                        ),
                        filled: true,
                        fillColor: CleverColors.bgCanvas,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            CleverRadius.field,
                          ),
                          borderSide: const BorderSide(
                            color: CleverColors.surfaceInverse,
                            width: CleverStrokes.hairline,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            CleverRadius.field,
                          ),
                          borderSide: const BorderSide(
                            color: CleverColors.surfaceInverse,
                            width: CleverStrokes.hairline,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            CleverRadius.field,
                          ),
                          borderSide: const BorderSide(
                            color: CleverColors.textPrimary,
                            width: CleverStrokes.focus,
                          ),
                        ),
                      ),
                      onChanged: (val) {
                        widget.controller.text = val;
                      },
                    );
                  },

              optionsViewBuilder: (context, onSelected, options) {
                final itemList = options.toList(growable: false);
                return Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Material(
                      color: Colors.transparent,
                      child: Container(
                        width: constraints.maxWidth,
                        constraints: const BoxConstraints(maxHeight: 240),
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: CleverColors.surfaceRaised,
                          borderRadius: BorderRadius.circular(
                            CleverRadius.field,
                          ),
                          border: Border.all(
                            color: CleverColors.borderSubtle,
                            width: CleverStrokes.hairline,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: CleverColors.surfaceInverse.withValues(
                                alpha: 0.08,
                              ),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          shrinkWrap: true,
                          itemCount: itemList.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            thickness: 1,
                            color: CleverColors.borderSubtle,
                          ),
                          itemBuilder: (BuildContext context, int index) {
                            final option = itemList[index];
                            return InkWell(
                              onTap: () => onSelected(option),
                              hoverColor: CleverColors.surfaceSelected.withValues(
                                alpha: 0.5,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                child: Text(
                                  option['label']!,
                                  style: CleverTypography.label.copyWith(
                                    color: CleverColors.textPrimary,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
