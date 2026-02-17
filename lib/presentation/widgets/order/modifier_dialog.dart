import 'package:flutter/material.dart';
import '../../../models/akivex/product.dart';
import '../../../models/akivex/product_modifier.dart';
import '../../../utils/currency_formatter.dart';

class ModifierDialog extends StatefulWidget {
  final Product product;
  final List<ProductModifier> modifiers;
  final Function(int) onModifierSelected;

  const ModifierDialog({
    super.key,
    required this.product,
    required this.modifiers,
    required this.onModifierSelected,
  });

  @override
  State<ModifierDialog> createState() => _ModifierDialogState();
}

class _ModifierDialogState extends State<ModifierDialog> {
  final Set<int> _selectedModifiers = {};

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),
            const Divider(height: 1),
            Expanded(child: _buildModifiersList()),
            const Divider(height: 1),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.tune,
                color: Theme.of(context).primaryColor,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Modificadores',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      widget.product.name,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModifiersList() {
    if (widget.modifiers.isEmpty) {
      return const Center(
        child: Text('No hay modificadores disponibles'),
      );
    }

    // Agrupar por tipo
    final grouped = <ModifierType, List<ProductModifier>>{};
    for (final modifier in widget.modifiers) {
      grouped.putIfAbsent(modifier.type, () => []).add(modifier);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: grouped.entries.map((entry) {
        return _buildModifierGroup(entry.key, entry.value);
      }).toList(),
    );
  }

  Widget _buildModifierGroup(
    ModifierType type,
    List<ProductModifier> modifiers,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            _getModifierTypeName(type),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ...modifiers.map((modifier) => _buildModifierTile(modifier)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildModifierTile(ProductModifier modifier) {
    final isSelected = _selectedModifiers.contains(modifier.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: isSelected ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? Theme.of(context).primaryColor
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: CheckboxListTile(
        value: isSelected,
        onChanged: (value) {
          setState(() {
            if (value == true) {
              _selectedModifiers.add(modifier.id);
            } else {
              _selectedModifiers.remove(modifier.id);
            }
          });
        },
        title: Text(
          modifier.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: modifier.description != null
            ? Text(modifier.description!)
            : null,
        secondary: _buildPriceChip(modifier.priceAdjustment),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    );
  }

  Widget _buildPriceChip(double priceAdjustment) {
    if (priceAdjustment == 0) {
      return const Chip(
        label: Text('Gratis', style: TextStyle(fontSize: 12)),
        backgroundColor: Colors.green,
        labelStyle: TextStyle(color: Colors.white),
        padding: EdgeInsets.symmetric(horizontal: 8),
      );
    }

    return Chip(
      label: Text(
        priceAdjustment > 0
            ? '+${CurrencyFormatter.format(priceAdjustment)}'
            : CurrencyFormatter.format(priceAdjustment),
        style: const TextStyle(fontSize: 12),
      ),
      backgroundColor: priceAdjustment > 0 ? Colors.orange : Colors.red,
      labelStyle: const TextStyle(color: Colors.white),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Cancelar'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _selectedModifiers.isEmpty
                  ? null
                  : () {
                      for (final modifierId in _selectedModifiers) {
                        widget.onModifierSelected(modifierId);
                      }
                      Navigator.pop(context);
                    },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                _selectedModifiers.isEmpty
                    ? 'Selecciona modificadores'
                    : 'Agregar (${_selectedModifiers.length})',
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getModifierTypeName(ModifierType type) {
    switch (type) {
      case ModifierType.addition:
        return '➕ Agregar';
      case ModifierType.removal:
        return '➖ Quitar';
      case ModifierType.substitution:
        return '🔄 Sustituir';
      case ModifierType.preparation:
        return '👨‍🍳 Preparación';
    }
  }
}
