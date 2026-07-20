import 'package:flutter/material.dart';

class SmartSearchBar extends StatefulWidget {
  const SmartSearchBar({super.key});

  @override
  State<SmartSearchBar> createState() => _SmartSearchBarState();
}

class _SmartSearchBarState extends State<SmartSearchBar> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: _isExpanded ? MediaQuery.of(context).size.width - 40 : 200,
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onTap: () => setState(() => _isExpanded = true),
              decoration: const InputDecoration(
                hintText: "Search food, drinks...",
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ),
          ),
          if (_isExpanded)
            IconButton(
              icon: const Icon(Icons.mic, color: Color(0xFF1B5E20)),
              onPressed: () => setState(() => _isExpanded = false),
            ),
        ],
      ),
    );
  }
}
