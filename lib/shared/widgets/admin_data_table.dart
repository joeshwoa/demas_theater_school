import 'package:flutter/material.dart';

import '../../core/responsive/breakpoints.dart';
import '../../core/theme/app_colors.dart';

class AdminTableColumn<T> {
  const AdminTableColumn({
    required this.label,
    required this.cellBuilder,
    this.flex = 1,
  });

  final String label;
  final Widget Function(T item) cellBuilder;
  final int flex;
}

class AdminDataTable<T> extends StatelessWidget {
  const AdminDataTable({
    super.key,
    required this.columns,
    required this.items,
    this.onTap,
    this.trailingBuilder,
  });

  final List<AdminTableColumn<T>> columns;
  final List<T> items;
  final void Function(T item)? onTap;
  final Widget Function(T item)? trailingBuilder;

  @override
  Widget build(BuildContext context) {
    if (Breakpoints.isMobileContext(context)) {
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppColors.radiusMd),
              side: const BorderSide(color: AppColors.border),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppColors.radiusMd),
              onTap: onTap != null ? () => onTap!(item) : null,
              child: Padding(
                padding: const EdgeInsets.all(AppColors.spacingMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final column in columns) ...[
                      Text(
                        column.label,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                      const SizedBox(height: 4),
                      column.cellBuilder(item),
                      const SizedBox(height: 8),
                    ],
                    if (trailingBuilder != null) trailingBuilder!(item),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: AppColors.divider,
            padding: const EdgeInsets.symmetric(
              horizontal: AppColors.spacingMd,
              vertical: AppColors.spacingSm,
            ),
            child: Row(
              children: [
                for (final column in columns)
                  Expanded(
                    flex: column.flex,
                    child: Text(
                      column.label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                if (trailingBuilder != null) const SizedBox(width: 48),
              ],
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];
              return InkWell(
                onTap: onTap != null ? () => onTap!(item) : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppColors.spacingMd,
                    vertical: AppColors.spacingSm,
                  ),
                  child: Row(
                    children: [
                      for (final column in columns)
                        Expanded(
                          flex: column.flex,
                          child: column.cellBuilder(item),
                        ),
                      if (trailingBuilder != null) trailingBuilder!(item),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
