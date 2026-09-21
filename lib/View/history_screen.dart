import 'package:azpire_new/utils/apptext.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:azpire_new/Controller/medication_history_provider.dart';
import 'package:azpire_new/Model/medication_history_model.dart';

import '../utils/appimages.dart';
import 'medication_historydetail.dart';


class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with WidgetsBindingObserver {
  String _userId = "";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadUserAndFetch();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        _triggerSyncAndFetch();
      }
    }
  }

  Future<void> _loadUserAndFetch() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getString('user_id') ?? "";
    });
    _triggerSyncAndFetch();
  }

  void _triggerSyncAndFetch() {
    if (_userId.isNotEmpty) {
      final provider =
      Provider.of<MedicationHistoryProvider>(context, listen: false);
      provider.syncAndFetchHistory(_userId).then((_) {
        if (provider.errorMessage != null) {
          Fluttertoast.showToast(
            msg: provider.errorMessage!,
            backgroundColor: Colors.red,
            textColor: Colors.white,
          );
        }
      });
    } else {
      print("⚠️ No user ID found in SharedPreferences.");
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'taken':
        return const Color(0xFF64748B);
      case 'missed':
        return const Color(0xFFE0392B);

      default:
        return Colors.blueGrey;
    }
  }

  // "2026-07-16" -> DateTime
  DateTime? _parseDate(String raw) {
    try {
      final parts = raw.split('-');
      return DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
    } catch (_) {
      return null;
    }
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  String _fullDateLabel(DateTime d) =>
      "${_months[d.month - 1]} ${d.day.toString().padLeft(2, '0')}, ${d.year}";

  String _groupLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    if (d == today) return 'Today';
    if (d == yesterday) return 'Yesterday';
    return "${_months[d.month - 1]} ${d.day}";
  }

  // Groups the flat list into ordered sections keyed by date, preserving
  // the order the items arrived in (does not re-sort within a date).
  List<MapEntry<String, List<MedicationHistoryModel>>> _groupByDate(
      List<MedicationHistoryModel> items) {
    final Map<String, List<MedicationHistoryModel>> grouped = {};
    for (final item in items) {
      grouped.putIfAbsent(item.takenDate, () => []).add(item);
    }
    final entries = grouped.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key)); // newest date first
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;
    final themeColor = const Color(0xff275176);
    Size size = MediaQuery
        .of(context)
        .size;
    return Scaffold(
      backgroundColor: const Color(0xFFEEF2F6),
      appBar: AppBar(
        title: const Text(
          "Medication History",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Get.back(),
        ),
        backgroundColor: Colors.white,
        foregroundColor: themeColor,
        elevation: 0.5,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet ? 850 : double.infinity,
            ),
            child: Consumer<MedicationHistoryProvider>(
              builder: (context, provider, child) {
                // if (provider.isLoading && provider.historyList.isEmpty) {
                //   return const Center(
                //     child: CircularProgressIndicator(
                //       color: AppColors.others,
                //     ),
                //   );
                // }
                if (provider.isLoading && provider.historyList.isEmpty) {
                  return Center(
                    child: Image.asset(
                      Appimages.applogo,
                      height: size.height * 0.07,
                      fit: BoxFit.contain,
                    ),
                  );
                }
                final sections = _groupByDate(provider.historyList);

                return RefreshIndicator(
                  color: AppColors.others,
                  onRefresh: () async {
                    _triggerSyncAndFetch();
                  },
                  child: provider.historyList.isEmpty
                      ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                          height:
                          MediaQuery.of(context).size.height * 0.3),
                      const Center(
                        child: Text(
                          "No medication history recorded yet.",
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 15,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  )
                      : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16.0),
                    itemCount: sections.length,
                    itemBuilder: (context, sectionIndex) {
                      final dateKey = sections[sectionIndex].key;
                      final items = sections[sectionIndex].value;
                      final parsedDate = _parseDate(dateKey);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Section header: "Today"  /  "Jul 10, 2026"
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 8, bottom: 8),
                            child: Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  parsedDate != null
                                      ? _groupLabel(parsedDate)
                                      : dateKey,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                Text(
                                  parsedDate != null
                                      ? _fullDateLabel(parsedDate)
                                      : '',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Rows for this date
                          ...items.map((item) {
                            final statusColor =
                            _getStatusColor(item.status);
                            final isTaken =
                                item.status.toLowerCase() == 'taken';

                            return InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                Get.to(() =>
                                    MedicationHistoryDetailScreen(
                                        item: item));
                              },
                              child: Container(
                                margin:
                                const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                  BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withOpacity(0.02),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    // Status icon circle
                                    // Container(
                                    //   padding: const EdgeInsets.all(6),
                                    //   decoration: BoxDecoration(
                                    //     color: statusColor
                                    //         .withOpacity(0.12),
                                    //     shape: BoxShape.circle,
                                    //   ),
                                    //   child: Icon(
                                    //     isTaken
                                    //         ? Icons.check
                                    //         : Icons.close,
                                    //     color: statusColor,
                                    //     size: 16,
                                    //   ),
                                    // ),
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      // decoration: BoxDecoration(
                                      //   color: statusColor.withOpacity(0.12),
                                      //   shape: BoxShape.circle,
                                      // ),
                                      child: Image.asset(
                                        isTaken ? Appimages.tickgreen : Appimages.wrong,
                                        width: 16,
                                        height: 16,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    // Time + medicine name/dosage
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.takenTime,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight:
                                              FontWeight.w700,
                                              color: Color(0xFF1E293B),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            "${item.medicineName} ${item.dosage}",
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Status label + chevron
                                    Text(
                                      item.status[0].toUpperCase() +
                                          item.status
                                              .substring(1)
                                              .toLowerCase(),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: statusColor,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.chevron_right,
                                      color: Color(0xFFCBD5E1),
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
