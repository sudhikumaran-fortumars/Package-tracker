import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:package_tracker/models/package_model.dart';
import 'package:package_tracker/providers/package_provider.dart';

class StatusFilterChips extends StatelessWidget {
  const StatusFilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PackageProvider>(
      builder: (context, provider, child) {
        return Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              FilterChip(
                label: const Text('All'),
                selected: provider.statusFilter == null,
                onSelected: (selected) {
                  if (selected) {
                    provider.setStatusFilter(null);
                  }
                },
              ),
              const SizedBox(width: 8),
              ...PackageStatus.values.map((status) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(status.displayName),
                    selected: provider.statusFilter == status,
                    onSelected: (selected) {
                      provider.setStatusFilter(selected ? status : null);
                    },
                    selectedColor: status.color.withOpacity(0.2),
                    checkmarkColor: status.color,
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class CarrierFilterChips extends StatelessWidget {
  const CarrierFilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PackageProvider>(
      builder: (context, provider, child) {
        return Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              FilterChip(
                label: const Text('All Carriers'),
                selected: provider.carrierFilter == null,
                onSelected: (selected) {
                  if (selected) {
                    provider.setCarrierFilter(null);
                  }
                },
              ),
              const SizedBox(width: 8),
              ...Carrier.values.map((carrier) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(carrier.displayName),
                    selected: provider.carrierFilter == carrier,
                    onSelected: (selected) {
                      provider.setCarrierFilter(selected ? carrier : null);
                    },
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class FilterChipsRow extends StatelessWidget {
  final List<FilterChipData> chips;
  final Function(FilterChipData)? onChipSelected;

  const FilterChipsRow({
    super.key,
    required this.chips,
    this.onChipSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: chips.map((chipData) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(chipData.label),
              selected: chipData.isSelected,
              onSelected: (selected) {
                if (onChipSelected != null) {
                  onChipSelected!(chipData);
                }
              },
              selectedColor: chipData.selectedColor,
              checkmarkColor: chipData.checkmarkColor,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class FilterChipData {
  final String label;
  final bool isSelected;
  final Color? selectedColor;
  final Color? checkmarkColor;
  final dynamic value;

  FilterChipData({
    required this.label,
    required this.isSelected,
    this.selectedColor,
    this.checkmarkColor,
    this.value,
  });
}