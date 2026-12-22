part of 'arena_screen.dart';

class _ArenaSection extends ConsumerStatefulWidget {
  const _ArenaSection({
    super.key,
    required this.domain,
    required this.section,
    required this.title,
    required this.summary,
    required this.navigation,
    this.onViewPlans,
  });
  final String domain;
  final String section;
  final String title;
  final ArenaData summary;
  final Widget Function(bool enabled) navigation;
  final VoidCallback? onViewPlans;

  @override
  ConsumerState<_ArenaSection> createState() => _ArenaSectionState();
}

class _ArenaSectionState extends ConsumerState<_ArenaSection> {
  int _tab = 0;
  String _search = '';
  final _searchController = TextEditingController();
  String _filter = '';
  String _dateFrom = '';
  String _dateTo = '';
  String _purchaseSource = '';
  final _catalogKey = Object();
  bool _busy = false;
  final _mtnShareForm = GlobalKey<FormState>();
  String _mtnQuantity = '';
  String _mtnCoupon = '';
  _MtnShareQuote? _mtnQuote;
  ArenaCatalogState get _catalogState =>
      ref.read(arenaCatalogNotifierProvider(_catalogKey));
  ArenaData get _data => _catalogState.data;
  List<ArenaData> get _items => _catalogState.items;
  bool get _loadingMore => _catalogState.loadState.isLoadMore;
  ArenaData get _walletSummary =>
      ref.read(arenaSummaryProvider(widget.domain)).valueOrNull?.data ??
      widget.summary;

  List<_Catalog> get _tabs => _catalogs[widget.section] ?? const [];
  _Catalog? get _catalog => _tabs.isEmpty ? null : _tabs[_tab];
  bool get _purchaseHistory => _catalog?.command == 'get_purchase_history';
  bool get _hasDateFilters =>
      _purchaseHistory || _catalog?.command == 'get_owned_features';
  ArenaRepository get _repository => ref.read(arenaRepositoryProvider);

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _tab) return;
    final keepSearch = widget.section == 'features';
    if (!keepSearch) _searchController.clear();
    setState(() {
      _tab = index;
      if (!keepSearch) _search = '';
      _filter = '';
      _dateFrom = '';
      _dateTo = '';
      _purchaseSource = '';
    });
    _load();
  }

  void _applySearch(String value) {
    final query = value.trim();
    if (_busy || query == _search) return;
    setState(() => _search = query);
    if (_catalog?.localSearch != true) _load();
  }

  void _updateMtnForm({
    String? quantity,
    String? coupon,
    _MtnShareQuote? quote,
  }) {
    setState(() {
      _mtnQuantity = quantity ?? _mtnQuantity;
      _mtnCoupon = coupon ?? _mtnCoupon;
      _mtnQuote = quote;
    });
  }

  Future<ArenaReply> _call(
    String command, {
    String? process,
    ArenaData fields = const {},
    List<XFile> attachments = const [],
  }) => _repository.call(
    ArenaRequest(
      command,
      process: process ?? _catalog?.process ?? arena,
      domain: widget.domain,
      fields: fields,
      attachments: attachments,
    ),
  );

  Future<void> _load({bool more = false}) async {
    final catalog = _catalog;
    if (catalog == null) return;

    final error = await ref
        .read(arenaCatalogNotifierProvider(_catalogKey).notifier)
        .load(
          ArenaRequest(
            catalog.command,
            process: catalog.process,
            domain: widget.domain,
            fields: {
              ?catalog.search: _search,
              ?catalog.filter: _filter.isEmpty
                  ? catalog.defaultFilter
                  : _filter,
              if (_hasDateFilters) ...{
                'date_from': ?(_dateFrom.isEmpty ? null : _dateFrom),
                'date_to': ?(_dateTo.isEmpty ? null : _dateTo),
              },
              if (_purchaseHistory) 'purchase_source': _purchaseSource,
            },
          ),
          cursor: catalog.cursor,
          more: more,
        );
    if (error != null) _notice(error.toString());
  }

  void _notice(String message, {bool isSuccess = false}) {
    if (!mounted) return;
    showTopSnackBar(
      context,
      SnackBar(content: Text(message)),
      isSuccess: isSuccess,
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on ArenaException catch (error) {
      if (error.uncertain) {
        _notice(
          'The result could not be confirmed. Refresh and check your activity before trying again.',
        );
      } else {
        _notice(error.message);
      }
      if (mounted && error.message.toLowerCase().contains('has changed')) {
        await _load();
      }
    } catch (_) {
      _notice('Could not complete this action.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit(
    String command, {
    String? process,
    ArenaData fields = const {},
    List<XFile> attachments = const [],
    bool retryable = false,
  }) async {
    final providers = ProviderScope.containerOf(context, listen: false);
    final recovery = ref.read(paymentRecoveryProvider(widget.domain).notifier);
    final tracked = PaymentRecovery.actions.contains(command);
    while (mounted) {
      try {
        final reply = tracked
            ? await recovery.pay(
                ArenaRequest(
                  command,
                  domain: widget.domain,
                  process: process ?? _catalog?.process ?? arena,
                  fields: fields,
                ),
              )
            : await _call(
                command,
                process: process,
                fields: fields,
                attachments: attachments,
              );
        _notice(reply.message, isSuccess: true);
        await Future.wait([
          // Home stays mounted while the user checks out in Marketplace.
          if (providers.exists(refreshDataNotifierProvider))
            providers.read(refreshDataNotifierProvider.notifier).refreshData(),
          if (mounted) ...[_load(), _refreshWallet()],
        ]);
        return;
      } on ArenaException catch (error) {
        if (tracked && error.uncertain) {
          throw const ArenaException(
            'Payment unconfirmed. Use Check status before paying again.',
          );
        }
        if (!error.uncertain || !retryable || !mounted) rethrow;
        final retry = await _confirm(
          'Result unconfirmed',
          'Retry with the same request reference to check the result.',
          label: 'Retry',
        );
        if (!retry) rethrow;
      }
    }
  }

  Future<void> _refreshWallet() => ref
      .refresh(arenaSummaryProvider(widget.domain).future)
      .then<void>((_) {}, onError: (Object _) {});

  Future<void> _selectDateRange() async {
    final values = await _form('Filter by date', [
      _Field('From (YYYY-MM-DD)', initial: _dateFrom),
      _Field('To (YYYY-MM-DD)', initial: _dateTo),
    ], label: 'Apply');
    if (!mounted || values == null) return;
    final format = DateFormat('yyyy-MM-dd');
    final from = format.tryParseStrict(values[0]);
    final to = format.tryParseStrict(values[1]);
    if ((values[0].isNotEmpty && from == null) ||
        (values[1].isNotEmpty && to == null) ||
        (from != null && to != null && from.isAfter(to))) {
      _notice('Enter a valid date range in YYYY-MM-DD format.');
      return;
    }
    setState(() {
      _dateFrom = values[0];
      _dateTo = values[1];
    });
    await _load();
  }

  Future<bool> _confirm(
    String title,
    String body, {
    String label = 'Confirm',
  }) async {
    if (!mounted) return false;
    return await showDialog<bool>(
          context: context,
          builder: (context) => _reviewDialog(
            context,
            title: Text(title),
            content: SizedBox(width: 460, child: Text(body)),
            actions: [
              TextButton(
                style: _arenaTextButtonStyle,
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: _arenaButtonStyle,
                onPressed: () => Navigator.pop(context, true),
                child: Text(label),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<List<String>?> _form(
    String title,
    List<_Field> fields, {
    String label = 'Continue',
  }) {
    if (!mounted) return Future.value();
    return showDialog<List<String>>(
      context: context,
      builder: (context) =>
          _ArenaForm(title: title, fields: fields, label: label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalogState = ref.watch(arenaCatalogNotifierProvider(_catalogKey));
    ref.watch(arenaSummaryProvider(widget.domain));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.navigation(!_busy),
        if (ref.watch(paymentRecoveryProvider(widget.domain)).isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final action
                    in ref.watch(paymentRecoveryProvider(widget.domain)).keys)
                  TextButton.icon(
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: Text('${_humanize(action)} · Check status'),
                    onPressed: _busy
                        ? null
                        : () => _run(() async {
                            try {
                              final reply = await ref
                                  .read(
                                    paymentRecoveryProvider(
                                      widget.domain,
                                    ).notifier,
                                  )
                                  .check(action);
                              _notice(reply.message, isSuccess: true);
                            } on ArenaException catch (error) {
                              if (!mounted) return;
                              final reference = ref.read(
                                paymentRecoveryProvider(widget.domain),
                              )[action];
                              if (reference == null) {
                                _notice(error.message);
                              } else {
                                await showDialog<void>(
                                  context: this.context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Payment unconfirmed'),
                                    content: SingleChildScrollView(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(error.message),
                                          const SizedBox(height: 12),
                                          const Text(
                                            'Check again later. If you contact support, include this reference.',
                                          ),
                                          const SizedBox(height: 8),
                                          SelectableText(reference),
                                        ],
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Close'),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            }
                            if (!mounted) return;
                            if (ref.exists(refreshDataNotifierProvider)) {
                              await ref
                                  .read(refreshDataNotifierProvider.notifier)
                                  .refreshData();
                            }
                            if (mounted) {
                              await Future.wait([_load(), _refreshWallet()]);
                            }
                          }),
                  ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: _headingStyle.copyWith(fontSize: 22),
                ),
              ),
              if (widget.onViewPlans != null &&
                  const {
                    'features',
                    'vendors',
                    'mobile_apps',
                  }.contains(widget.section))
                TextButton(
                  style: autobizCompactActionStyle,
                  onPressed: _busy ? null : widget.onViewPlans,
                  child: const Text('My plans'),
                ),
            ],
          ),
        ),
        if (_catalog?.search != null || _catalog?.localSearch == true)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              enabled: !_busy,
              textInputAction: TextInputAction.search,
              onSubmitted: _applySearch,
              decoration: InputDecoration(
                hintText: 'Search ${widget.title.toLowerCase()}',
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                suffixIcon: IconButton(
                  tooltip: 'Search',
                  onPressed: _busy
                      ? null
                      : () {
                          FocusScope.of(context).unfocus();
                          _applySearch(_searchController.text);
                        },
                  icon: const Icon(Icons.search),
                ),
              ),
            ),
          ),
        if (_tabs.length > 1)
          _ArenaTabs(
            labels: [for (final tab in _tabs) tab.label],
            selectedIndex: _tab,
            onSelected: _busy ? null : _selectTab,
          ),
        if (_hasDateFilters || _catalog?.options.isNotEmpty == true)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Wrap(
              spacing: 8,
              children: [
                if (_hasDateFilters)
                  ActionChip(
                    shape: const StadiumBorder(),
                    avatar: const Icon(Icons.date_range_outlined, size: 16),
                    label: Text(
                      _dateFrom.isEmpty && _dateTo.isEmpty
                          ? 'Dates'
                          : '${_dateFrom.isEmpty ? 'Any date' : _dateFrom} – ${_dateTo.isEmpty ? 'Today' : _dateTo}',
                    ),
                    onPressed: _busy ? null : _selectDateRange,
                  ),
                if (_purchaseHistory)
                  PopupMenuButton<String>(
                    enabled: !_busy,
                    onSelected: (value) {
                      setState(() => _purchaseSource = value);
                      _load();
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: '',
                        child: Text('All sources'),
                      ),
                      for (final entry in arenaMap(_data['sources']).entries)
                        PopupMenuItem(
                          value: entry.key,
                          child: Text(arenaText(entry.value)),
                        ),
                    ],
                    child: Chip(
                      shape: const StadiumBorder(),
                      avatar: const Icon(Icons.expand_more_rounded, size: 16),
                      label: Text(
                        _purchaseSource.isEmpty
                            ? 'All sources'
                            : _firstText([
                                arenaMap(_data['sources'])[_purchaseSource],
                                _humanize(_purchaseSource),
                              ]),
                      ),
                    ),
                  ),
                if (_catalog?.options.isNotEmpty == true)
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      setState(() => _filter = value);
                      _load();
                    },
                    enabled: !_busy,
                    itemBuilder: (context) => [
                      for (final option in _catalog!.options.entries)
                        PopupMenuItem(
                          value: option.key,
                          child: Text(option.value),
                        ),
                    ],
                    child: Chip(
                      shape: const StadiumBorder(),
                      avatar: const Icon(Icons.expand_more_rounded, size: 16),
                      label: Text(_catalog!.options[_filter] ?? 'Filter'),
                    ),
                  ),
                if (_purchaseHistory &&
                    [
                      _search,
                      _filter,
                      _purchaseSource,
                      _dateFrom,
                      _dateTo,
                    ].any((value) => value.isNotEmpty))
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () {
                            _searchController.clear();
                            setState(() {
                              _search = _filter = _purchaseSource = _dateFrom =
                                  _dateTo = '';
                            });
                            _load();
                          },
                    child: const Text('Clear filters'),
                  ),
              ],
            ),
          ),
        Expanded(child: _body(catalogState)),
      ],
    );
  }

  Widget _body(ArenaCatalogState catalogState) {
    final error = catalogState.error;
    if (error != null) return _ArenaError(error: error, retry: _load);
    if (_catalog != null &&
        (catalogState.loadState.isLoading ||
            catalogState.loadState.isInitial)) {
      return const _ArenaLoading();
    }
    final content = _serviceContent();
    final pagination = arenaMap(_data['pagination']);
    final withVideos = _catalog?.defaultFilter == 'with_videos';
    final visibleRows = withVideos
        ? _items.where((row) => _catalogVideoUri(row) != null).toList()
        : _catalog?.localSearch == true && _search.isNotEmpty
        ? _items.where((row) {
            final searchable = '${_rowName(row)} ${arenaText(row['platform'])}';
            return searchable.toLowerCase().contains(_search.toLowerCase());
          }).toList()
        : _items;
    final items = _catalog?.command == 'get_owned_mobile_apps'
        ? _withOwnedAppPlans(
            visibleRows,
            ref.watch(_ownedAppPlansProvider(widget.domain)).valueOrNull ??
                const [],
          )
        : visibleRows;
    return RefreshIndicator(
      onRefresh: () async {
        if (_busy) return;
        if (widget.section == 'mtn_share_count') {
          ref.invalidate(_mtnShareBalanceProvider(widget.domain));
        }
        if (_catalog?.command == 'get_hosting') {
          ref.invalidate(_activeHostingPlanProvider(widget.domain));
        }
        if (_catalog?.command == 'get_owned_mobile_apps') {
          ref.invalidate(_ownedAppPlansProvider(widget.domain));
        }
        await Future.wait([_load(), _refreshWallet()]);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
        children: [
          ...content,
          if (items.isNotEmpty)
            if (_catalog?.itemType != null)
              LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 12.0;
                  final columns = constraints.maxWidth >= 620 ? 2 : 1;
                  final width =
                      (constraints.maxWidth - gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: gap,
                    children: [
                      for (final row in items)
                        SizedBox(width: width, child: _catalogTile(row)),
                    ],
                  );
                },
              )
            else
              for (final row in items) _catalogTile(row),
          if (content.isEmpty && items.isEmpty)
            ListTile(
              title: Text(
                widget.section == 'pay_small_small'
                    ? 'No Pay Small-Small plans match this filter.'
                    : withVideos
                    ? 'No features with videos to show.'
                    : _search.isEmpty
                    ? 'Nothing to show yet.'
                    : 'No matching results.',
              ),
            ),
          if (pagination['has_more'] == true &&
              (_catalog?.cursor != true || pagination['next_cursor'] != null))
            TextButton(
              onPressed: _busy || _loadingMore ? null : () => _load(more: true),
              child: Text(_loadingMore ? 'Loading…' : 'Load more'),
            ),
        ],
      ),
    );
  }
}
