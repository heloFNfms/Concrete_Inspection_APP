import 'package:flutter/material.dart';

class MultiSelectWidget extends StatefulWidget {
  final String label;
  final String hint;
  final List<int> selectedIds;
  final List<Map<String, dynamic>> options;
  final String idKey;
  final String nameKey;
  final Function(List<int>) onChanged;
  final bool enabled;

  const MultiSelectWidget({
    super.key,
    required this.label,
    required this.hint,
    required this.selectedIds,
    required this.options,
    required this.idKey,
    required this.nameKey,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  State<MultiSelectWidget> createState() => _MultiSelectWidgetState();
}

class _MultiSelectWidgetState extends State<MultiSelectWidget> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredOptions = [];
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _filteredOptions = widget.options;
  }

  @override
  void didUpdateWidget(MultiSelectWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.options != widget.options) {
      _filteredOptions = widget.options;
      _searchController.clear();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterOptions(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredOptions = widget.options;
      } else {
        _filteredOptions = widget.options.where((option) {
          final name = option[widget.nameKey]?.toString().toLowerCase() ?? '';
          return name.contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  void _toggleSelection(int id) {
    if (!widget.enabled) return;

    final List<int> newSelectedIds = List.from(widget.selectedIds);
    if (newSelectedIds.contains(id)) {
      newSelectedIds.remove(id);
    } else {
      newSelectedIds.add(id);
    }
    widget.onChanged(newSelectedIds);
  }

  void _selectAll() {
    if (!widget.enabled) return;

    final allIds = _filteredOptions
        .map((option) => option[widget.idKey] as int)
        .toList();
    widget.onChanged(allIds);
  }

  void _clearAll() {
    if (!widget.enabled) return;

    widget.onChanged([]);
  }

  String _getSelectedText() {
    if (widget.selectedIds.isEmpty) {
      return widget.hint;
    }

    if (widget.selectedIds.length == 1) {
      final selectedOption = widget.options.firstWhere(
        (option) => option[widget.idKey] == widget.selectedIds.first,
        orElse: () => {},
      );
      return selectedOption[widget.nameKey]?.toString() ?? widget.hint;
    }

    return '已选择 ${widget.selectedIds.length} 项';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 选择框
        InkWell(
          onTap: widget.enabled
              ? () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                }
              : null,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(
                color: widget.enabled ? Colors.grey[400]! : Colors.grey[300]!,
              ),
              borderRadius: BorderRadius.circular(4),
              color: widget.enabled ? Colors.white : Colors.grey[100],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _getSelectedText(),
                    style: TextStyle(
                      fontSize: 16,
                      color: widget.selectedIds.isEmpty
                          ? Colors.grey[600]
                          : (widget.enabled
                                ? Colors.black87
                                : Colors.grey[600]),
                    ),
                  ),
                ),
                Icon(
                  _isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: widget.enabled ? Colors.grey[600] : Colors.grey[400],
                ),
              ],
            ),
          ),
        ),

        // 展开的选项列表
        if (_isExpanded && widget.enabled) ...[
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(4),
              color: Colors.white,
            ),
            child: Column(
              children: [
                // 搜索框和操作按钮
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      // 搜索框
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: '搜索${widget.label}',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          isDense: true,
                        ),
                        onChanged: _filterOptions,
                      ),
                      const SizedBox(height: 8),
                      // 操作按钮
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: _selectAll,
                            icon: const Icon(Icons.select_all, size: 16),
                            label: const Text('全选'),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            onPressed: _clearAll,
                            icon: const Icon(Icons.clear_all, size: 16),
                            label: const Text('清空'),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '已选择: ${widget.selectedIds.length}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 选项列表
                Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: _filteredOptions.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: Text(
                              '暂无数据',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          itemCount: _filteredOptions.length,
                          itemBuilder: (context, index) {
                            final option = _filteredOptions[index];
                            final id = option[widget.idKey] as int;
                            final name =
                                option[widget.nameKey]?.toString() ?? '';
                            final isSelected = widget.selectedIds.contains(id);

                            return InkWell(
                              onTap: () => _toggleSelection(id),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.blue[50]
                                      : Colors.transparent,
                                ),
                                child: Row(
                                  children: [
                                    Checkbox(
                                      value: isSelected,
                                      onChanged: (_) => _toggleSelection(id),
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        name,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: isSelected
                                              ? Colors.blue[700]
                                              : Colors.black87,
                                          fontWeight: isSelected
                                              ? FontWeight.w500
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
