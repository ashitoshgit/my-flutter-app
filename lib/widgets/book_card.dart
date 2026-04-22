import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../theme/app_theme.dart';

class BookCard extends StatelessWidget {
  final BookModel book;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onIssue;
  final VoidCallback onReturn;

  const BookCard({
    super.key,
    required this.book,
    required this.onEdit,
    required this.onDelete,
    required this.onIssue,
    required this.onReturn,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withAlpha(26),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.menu_book_rounded, color: AppTheme.primary, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text('by ${book.author}',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              )),
              const SizedBox(width: 8),
              _StatusBadge(available: book.isAvailable),
            ]),

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),

            // Info chips
            Row(children: [
              _InfoChip(label: 'ISBN',      value: book.isbn),
              const SizedBox(width: 6),
              _InfoChip(label: 'Total',     value: '${book.quantity}'),
              const SizedBox(width: 6),
              _InfoChip(
                label: 'Available',
                value: '${book.availableCount}',
                valueColor: book.isAvailable ? AppTheme.success : AppTheme.error,
              ),
            ]),

            // Progress bar (only if some issued)
            if (book.issuedCount > 0) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: book.issuedCount / book.quantity,
                  minHeight: 5,
                  backgroundColor: AppTheme.divider.withAlpha(77),
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accent),
                ),
              ),
              const SizedBox(height: 4),
              Text('${book.issuedCount} of ${book.quantity} issued',
                style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
            ],

            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 8),

            // Actions
            Wrap(spacing: 6, runSpacing: 4, children: [
              _ActionBtn(label: 'Issue',  icon: Icons.outbox_outlined,
                color: AppTheme.primary,  onTap: book.isAvailable ? onIssue : null),
              _ActionBtn(label: 'Return', icon: Icons.move_to_inbox_outlined,
                color: AppTheme.success,  onTap: book.issuedCount > 0 ? onReturn : null),
              _ActionBtn(label: 'Edit',   icon: Icons.edit_outlined,
                color: AppTheme.accent,   onTap: onEdit),
              _ActionBtn(label: 'Delete', icon: Icons.delete_outline,
                color: AppTheme.error,    onTap: onDelete),
            ]),
          ],
        ),
      ),
    );
  }
}

// ── Status badge ─────────────────────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final bool available;
  const _StatusBadge({required this.available});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: available ? AppTheme.success.withAlpha(31) : AppTheme.error.withAlpha(31),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      available ? 'Available' : 'Unavailable',
      style: TextStyle(
        fontSize: 11, fontWeight: FontWeight.w600,
        color: available ? AppTheme.success : AppTheme.error,
      ),
    ),
  );
}

// ── Info chip ─────────────────────────────────────────────────────────────────
class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _InfoChip({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
        const SizedBox(height: 2),
        Text(value,
          style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w600,
            color: valueColor ?? AppTheme.textPrimary,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ]),
    ),
  );
}

// ── Action button ─────────────────────────────────────────────────────────────
class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _ActionBtn({required this.label, required this.icon,
    required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: disabled ? AppTheme.divider.withAlpha(51) : color.withAlpha(26),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 13, color: disabled ? AppTheme.divider : color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(
            fontSize: 11, fontWeight: FontWeight.w600,
            color: disabled ? AppTheme.divider : color,
          )),
        ]),
      ),
    );
  }
}
