import 'package:flutter/material.dart';

/// Kartu kecil untuk melihat detail data berdasarkan ID.
class IdLookupCard extends StatefulWidget {
  final String label;
  final int nimId;
  final void Function(int id) onSubmit;

  const IdLookupCard({
    super.key,
    required this.label,
    required this.nimId,
    required this.onSubmit,
  });

  @override
  State<IdLookupCard> createState() => _IdLookupCardState();
}

class _IdLookupCardState extends State<IdLookupCard> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void submit() {
    final id = int.tryParse(controller.text.trim());
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan ID berupa angka yang valid')),
      );
      return;
    }
    widget.onSubmit(id);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    onSubmitted: (_) => submit(),
                    decoration: InputDecoration(
                      isDense: true,
                      border: const OutlineInputBorder(),
                      hintText: 'Contoh: ${widget.nimId}',
                      prefixIcon: const Icon(Icons.numbers),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: submit, child: const Text('Lihat')),
              ],
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => widget.onSubmit(widget.nimId),
                icon: const Icon(Icons.badge_outlined, size: 18),
                label: Text('Pakai ID dari NIM (${widget.nimId})'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
