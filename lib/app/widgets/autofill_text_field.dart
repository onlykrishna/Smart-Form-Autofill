import 'dart:async';
import 'package:flutter/material.dart';
import 'package:smart_autofill/app/data/services/autofill_service.dart';

/// A smart TextField with real-time suggestions dropdown,
/// fuzzy matching, and animated autofill highlight.
class AutofillTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final FocusNode? nextFocusNode;
  final bool enabled;
  final int maxLines;
  final String? hint;

  /// If provided, overrides the database lookup with a static list.
  final List<String>? staticSuggestions;

  /// Called when user selects a suggestion.
  final void Function(String value)? onSuggestionSelected;

  /// Called on every change.
  final void Function(String value)? onChanged;

  /// Debounce ms for suggestion queries.
  final int debounceMs;

  /// Max suggestions to show.
  final int suggestionLimit;

  const AutofillTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.focusNode,
    this.nextFocusNode,
    this.enabled = true,
    this.maxLines = 1,
    this.hint,
    this.staticSuggestions,
    this.onSuggestionSelected,
    this.onChanged,
    this.debounceMs = 120,
    this.suggestionLimit = 5,
  });

  @override
  State<AutofillTextField> createState() => _AutofillTextFieldState();
}

class _AutofillTextFieldState extends State<AutofillTextField>
    with SingleTickerProviderStateMixin {
  List<SuggestionItem> _suggestions = [];
  bool _showSuggestions = false;
  bool _autofilled = false;
  Timer? _debounce;

  late AnimationController _highlightCtrl;
  late Animation<Color?> _highlightAnim;

  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);

    _highlightCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _highlightAnim = ColorTween(
      begin: const Color(0xFFE8F5E9),
      end: Colors.transparent,
    ).animate(CurvedAnimation(parent: _highlightCtrl, curve: Curves.easeOut));
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      _loadSuggestions(widget.controller.text);
    } else {
      setState(() => _showSuggestions = false);
    }
  }

  void _loadSuggestions(String query) {
    _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: widget.debounceMs), () async {
      if (!mounted) return;

      if (widget.staticSuggestions != null) {
        final filtered = widget.staticSuggestions!
            .where((s) => s.toLowerCase().contains(query.toLowerCase()))
            .take(widget.suggestionLimit)
            .map((s) => SuggestionItem(
                  value: s,
                  usageCount: 1,
                  lastUsed: DateTime.now(),
                  matchScore: s.toLowerCase().startsWith(query.toLowerCase())
                      ? 10
                      : 5,
                ))
            .toList();
        if (mounted) {
          setState(() {
            _suggestions = filtered;
            _showSuggestions = filtered.isNotEmpty && _focusNode.hasFocus;
          });
        }
        return;
      }

      try {
        final fieldKey = _labelToFieldKey(widget.label);
        final sugs = await AutofillService.to.getSuggestions(
          fieldKey,
          query,
          limit: widget.suggestionLimit,
        );
        if (mounted) {
          setState(() {
            _suggestions = sugs;
            _showSuggestions = sugs.isNotEmpty && _focusNode.hasFocus;
          });
        }
      } catch (_) {}
    });
  }

  String _labelToFieldKey(String label) {
    return label
        .toLowerCase()
        .replaceAll(' ', '_')
        .replaceAll(RegExp(r'[^a-z_]'), '');
  }

  void _selectSuggestion(String value) {
    widget.controller.text = value;
    widget.controller.selection =
        TextSelection.collapsed(offset: value.length);

    setState(() {
      _showSuggestions = false;
      _autofilled = true;
    });

    _highlightCtrl.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _autofilled = false);
    });

    widget.onSuggestionSelected?.call(value);
    widget.onChanged?.call(value);

    if (widget.nextFocusNode != null) {
      widget.nextFocusNode!.requestFocus();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _highlightCtrl.dispose();
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _highlightAnim,
          builder: (context, child) {
            return TextFormField(
              controller: widget.controller,
              focusNode: _focusNode,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              enabled: widget.enabled,
              maxLines: widget.maxLines,
              validator: widget.validator,
              onChanged: (val) {
                _loadSuggestions(val);
                widget.onChanged?.call(val);
              },
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                labelText: widget.label,
                hintText: widget.hint,
                prefixIcon: Icon(widget.icon,
                    size: 20, color: theme.colorScheme.primary),
                suffixIcon: widget.controller.text.isNotEmpty
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_autofilled)
                            Container(
                              margin: const EdgeInsets.only(right: 4),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Autofilled',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF2E7D32),
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              widget.controller.clear();
                              _loadSuggestions('');
                              widget.onChanged?.call('');
                            },
                            splashRadius: 16,
                          ),
                        ],
                      )
                    : null,
                filled: true,
                fillColor: _autofilled
                    ? (_highlightAnim.value ?? theme.inputDecorationTheme.fillColor)
                    : theme.inputDecorationTheme.fillColor,
                border: OutlineInputBorder(
                  borderRadius: _showSuggestions
                      ? const BorderRadius.vertical(top: Radius.circular(10))
                      : BorderRadius.circular(10),
                  borderSide: BorderSide(
                      color: _showSuggestions
                          ? theme.colorScheme.primary
                          : Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: _showSuggestions
                      ? const BorderRadius.vertical(top: Radius.circular(10))
                      : BorderRadius.circular(10),
                  borderSide: BorderSide(
                      color: _showSuggestions
                          ? theme.colorScheme.primary
                          : Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: _showSuggestions
                      ? const BorderRadius.vertical(top: Radius.circular(10))
                      : BorderRadius.circular(10),
                  borderSide: BorderSide(
                      color: theme.colorScheme.primary, width: 2),
                ),
              ),
            );
          },
        ),

        // ── Suggestions dropdown ───────────────────────────────────────────
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 150),
          child: _showSuggestions && _suggestions.isNotEmpty
              ? _SuggestionsDropdown(
                  suggestions: _suggestions,
                  query: widget.controller.text,
                  onSelected: _selectSuggestion,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _SuggestionsDropdown extends StatelessWidget {
  final List<SuggestionItem> suggestions;
  final String query;
  final void Function(String) onSelected;

  const _SuggestionsDropdown({
    required this.suggestions,
    required this.query,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 220),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2),
        borderRadius:
            const BorderRadius.vertical(bottom: Radius.circular(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: suggestions.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, color: Colors.grey.shade100),
        itemBuilder: (context, index) {
          final item = suggestions[index];
          return _SuggestionTile(
            item: item,
            query: query,
            onTap: () => onSelected(item.value),
          );
        },
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  final SuggestionItem item;
  final String query;
  final VoidCallback onTap;

  const _SuggestionTile({
    required this.item,
    required this.query,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.history, size: 16, color: Colors.grey.shade400),
            const SizedBox(width: 10),
            Expanded(
              child: _HighlightedText(
                text: item.value,
                query: query,
              ),
            ),
            if (item.usageCount > 1)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${item.usageCount}x',
                  style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF1565C0),
                      fontWeight: FontWeight.w600),
                ),
              ),
            const SizedBox(width: 6),
            Icon(Icons.north_west, size: 14, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}

/// Renders text with the matching [query] portion in bold/blue.
class _HighlightedText extends StatelessWidget {
  final String text;
  final String query;

  const _HighlightedText({required this.text, required this.query});

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) {
      return Text(text,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500));
    }

    final lower = text.toLowerCase();
    final q = query.toLowerCase();
    final idx = lower.indexOf(q);

    if (idx < 0) {
      return Text(text,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500));
    }

    return Text.rich(TextSpan(children: [
      if (idx > 0)
        TextSpan(
            text: text.substring(0, idx),
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87)),
      TextSpan(
          text: text.substring(idx, idx + q.length),
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1565C0))),
      TextSpan(
          text: text.substring(idx + q.length),
          style: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87)),
    ]));
  }
}
