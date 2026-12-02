// The Dictionary tab: the search box, the category chips, the hands filter
// and the grid of sign cards. It keeps the current search text and the
// chosen filters in its state and asks filterSigns() for the list to show.

import 'package:flutter/material.dart';

import 'package:final_project/data/favorites_store.dart';
import 'package:final_project/data/sign_data.dart';
import 'package:final_project/data/sign_filter.dart';
import 'package:final_project/models/sign.dart';
import 'package:final_project/screens/dictionary/compare_screen.dart';
import 'package:final_project/screens/dictionary/find_by_camera_screen.dart';
import 'package:final_project/screens/dictionary/sign_detail_screen.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/sign_card.dart';

/// The ASL Dictionary page.
class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

/// Holds the search text, the filters and the last opened sign.
class _DictionaryScreenState extends State<DictionaryScreen> {
  /// Holds the text the user typed in the search box.
  final TextEditingController _searchController = TextEditingController();

  /// The current search text, kept separately so the build method can use it.
  String _searchText = '';

  /// The selected category chip: 'all', 'alphabet', 'words' or 'favorites'.
  String _selectedCategory = 'all';

  /// The selected hands option: 'any', 'one' or 'two'.
  String _selectedHands = 'any';

  /// The id of the sign the user opened last, so its card stays highlighted.
  String _selectedSignId = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Keeps the typed text and refreshes the results on every key press.
  void _onSearchChanged(String text) {
    setState(() {
      _searchText = text;
    });
  }

  /// Empties the search box when the clear button is tapped.
  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchText = '';
    });
  }

  /// Switches the category chip.
  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  /// Switches the hands filter. The dropdown hands us a nullable value.
  void _onHandsSelected(String? hands) {
    if (hands == null) {
      return;
    }
    setState(() {
      _selectedHands = hands;
    });
  }

  /// Opens the detail page of a sign and refreshes the grid afterwards.
  Future<void> _openSignDetail(Sign sign) async {
    setState(() {
      _selectedSignId = sign.id;
    });
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return SignDetailScreen(sign: sign);
        },
      ),
    );
    if (!mounted) {
      return;
    }
    // The user may have added or removed a favorite on the detail page,
    // so the grid is rebuilt with the new favorites list.
    setState(() {});
  }

  /// Opens the camera placeholder page.
  void _openFindByCamera() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return const FindByCameraScreen();
        },
      ),
    );
  }

  /// Opens the compare page with nothing chosen yet.
  void _openCompare() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return const CompareScreen();
        },
      ),
    );
  }

  /// Returns the result count line, for example "26 signs".
  String _resultCountText(int count) {
    if (count == 1) {
      return '1 sign';
    }
    return '$count signs';
  }

  /// Returns the line shown when no sign matches the filters.
  String _emptyStateText() {
    if (_selectedCategory == 'favorites') {
      return 'No favorites yet. Tap ♥ on a sign to save it.';
    }
    return 'No signs found. Try another search.';
  }

  /// Builds the clear button, which only appears once text is typed.
  Widget? _buildClearButton() {
    if (_searchText.isEmpty) {
      return null;
    }
    return IconButton(
      icon: const Icon(Icons.clear),
      tooltip: 'Clear search',
      onPressed: _clearSearch,
    );
  }

  /// Builds the search box at the top of the page.
  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: _onSearchChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search a letter or word…',
        prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
        suffixIcon: _buildClearButton(),
      ),
    );
  }

  /// Builds one category chip.
  Widget _buildCategoryChip(String category) {
    bool isSelected = category == _selectedCategory;
    return ChoiceChip(
      label: Text(categoryFilterLabel(category)),
      selected: isSelected,
      showCheckmark: false,
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primaryDark,
      side: const BorderSide(color: AppColors.border),
      labelStyle: TextStyle(
        color: _chipTextColor(isSelected),
        fontWeight: FontWeight.w600,
      ),
      onSelected: (bool selected) => _onCategorySelected(category),
    );
  }

  /// Picks the text color of a chip.
  Color _chipTextColor(bool isSelected) {
    if (isSelected) {
      return Colors.white;
    }
    return AppColors.textPrimary;
  }

  /// Builds the row of All, Alphabet, Words and Favorites chips.
  Widget _buildCategoryChips() {
    List<Widget> chips = [];
    for (String category in categoryFilters) {
      chips.add(_buildCategoryChip(category));
    }
    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }

  /// Builds the menu entries of the Hands dropdown.
  List<DropdownMenuItem<String>> _buildHandsItems() {
    List<DropdownMenuItem<String>> items = [];
    for (String hands in handsFilters) {
      items.add(
        DropdownMenuItem<String>(
          value: hands,
          child: Text(handsFilterLabel(hands)),
        ),
      );
    }
    return items;
  }

  /// Builds the Hands dropdown and the result count next to it.
  Widget _buildHandsRow(int resultCount) {
    return Row(
      children: [
        const Text(
          'Hands',
          maxLines: 1,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 10),
        // The menu keeps three fifths of the free width and the count two
        // fifths, so a large system text size cannot squeeze the menu.
        Expanded(
          flex: 3,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: DropdownButton<String>(
              value: _selectedHands,
              onChanged: _onHandsSelected,
              items: _buildHandsItems(),
              isExpanded: true,
              underline: const SizedBox.shrink(),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: Text(
            _resultCountText(resultCount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ),
      ],
    );
  }

  /// Builds the Find by camera and Compare buttons.
  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedActionButton(
            label: 'Find by camera',
            icon: Icons.camera_alt_outlined,
            onPressed: _openFindByCamera,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedActionButton(
            label: 'Compare',
            icon: Icons.compare_arrows,
            onPressed: _openCompare,
          ),
        ),
      ],
    );
  }

  /// Builds the three column grid of sign cards.
  Widget _buildGrid(List<Sign> results) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: results.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (BuildContext context, int index) {
        Sign sign = results[index];
        return SignCard(
          label: sign.label,
          isSelected: sign.id == _selectedSignId,
          onTap: () => _openSignDetail(sign),
        );
      },
    );
  }

  /// Builds the message shown when the filters match no sign.
  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.search_off, size: 44, color: AppColors.textMuted),
            const SizedBox(height: 10),
            Text(
              _emptyStateText(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the scrolling body under the page header.
  Widget _buildBody(List<Sign> results) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSearchBar(),
          const SizedBox(height: 12),
          _buildCategoryChips(),
          const SizedBox(height: 12),
          _buildHandsRow(results.length),
          const SizedBox(height: 12),
          _buildActionButtons(),
          const SizedBox(height: 12),
          if (results.isEmpty) _buildEmptyState(),
          if (results.isNotEmpty) _buildGrid(results),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Sign> results = filterSigns(
      allSigns,
      _searchText,
      _selectedCategory,
      _selectedHands,
      FavoritesStore.instance.favoriteSignIds,
    );
    return Column(
      children: [
        const AslHeader(title: 'ASL Dictionary', pageKey: 'dictionary'),
        Expanded(child: _buildBody(results)),
      ],
    );
  }
}
