import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../models/property_model.dart';
import '../../models/survey_request_model.dart';
import '../../services/property_service.dart';
import '../../services/survey_service.dart';
import 'survey_shared.dart';

// ═══════════════════════════════════════════════════════════════
// COLORS
// ═══════════════════════════════════════════════════════════════
const Color surveyBrown = Color(0xFF8B4513);
const Color surveyCreamBg = Color(0xFFF8F4EF);
const Color surveyInk = Color(0xFF2B2B2B);
const Color surveyMuted = Color(0xFF777777);
const Color surveyGreen = Color(0xFF1FA45B);

// ═══════════════════════════════════════════════════════════════
// SURVEY DETAIL PAGE
// ═══════════════════════════════════════════════════════════════
class SurveyDetailPage extends StatefulWidget {
  const SurveyDetailPage({
    super.key,
    required this.surveyId,
    required this.propertyId,
    required this.propertyTitle,
  });

  final int surveyId;
  final int propertyId;
  final String propertyTitle;

  @override
  State<SurveyDetailPage> createState() =>
      _SurveyDetailPageState();
}

class _SurveyDetailPageState
    extends State<SurveyDetailPage> {
  final SurveyService _svc = SurveyService();
  final PropertyService _propSvc =
      PropertyService();

  SurveyRequestModel? _survey;
  PropertyModel? _property;

  bool _isLoading = true;
  bool _localeReady = false;

  String? _error;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await initializeDateFormatting('id_ID');

    if (!mounted) return;

    setState(() {
      _localeReady = true;
    });

    await _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response =
          await _svc.getMySurveyRequests();

      if (!mounted) return;

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        final list =
            _svc.parseSurveys(response.body);

        final match = list.where(
          (s) => s.id == widget.surveyId,
        );

        if (match.isNotEmpty) {
          setState(() {
            _survey = match.first;
            _isLoading = false;
          });

          try {
            final pr =
                await _propSvc.getPropertyDetail(
              widget.propertyId,
            );

            if (pr.statusCode >= 200 &&
                pr.statusCode < 300 &&
                mounted) {
              setState(() {
                _property = _propSvc
                    .parsePropertyDetail(pr.body);
              });
            }
          } catch (_) {}

          return;
        }
      }

      setState(() {
        _error =
            'Data survei tidak ditemukan.';
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  // ═══════════════════════════════════════════════════════════
  // CANCEL SURVEY
  // ═══════════════════════════════════════════════════════════
  Future<void> _cancelSurvey() async {
    final confirmed =
        await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(20),
          ),
          backgroundColor:
              surveyCreamBg,
          title: const Text(
            'Batalkan Survei?',
            style: TextStyle(
              fontWeight:
                  FontWeight.w900,
              color: surveyInk,
            ),
          ),
          content: const Text(
            'Pengajuan survei akan dibatalkan.',
            style: TextStyle(
              color: surveyMuted,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                    context, false);
              },
              child: const Text(
                'Tidak',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                    context, true);
              },
              style:
                  FilledButton.styleFrom(
                backgroundColor:
                    const Color(
                  0xFFB84040,
                ),
              ),
              child:
                  const Text('Ya'),
            ),
          ],
        );
      },
    );

    if (confirmed != true ||
        !mounted) return;

    try {
      final response =
          await _svc.cancelSurveyRequest(
        widget.surveyId,
      );

      if (!mounted) return;

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text(
              'Survei berhasil dibatalkan',
            ),
            backgroundColor:
                surveyGreen,
          ),
        );

        await _load();
      }
    } catch (_) {}
  }

  // ═══════════════════════════════════════════════════════════
  // FORMATTER
  // ═══════════════════════════════════════════════════════════
  String _fmtLong(String? value) {
    if (value == null ||
        value.trim().isEmpty) {
      return '-';
    }

    try {
      return _localeReady
          ? DateFormat(
              'd MMMM yyyy',
              'id_ID',
            ).format(
              DateTime.parse(
                  value.trim()),
            )
          : value;
    } catch (_) {
      return value;
    }
  }

  String _fmtTime(String? value) {
    if (value == null ||
        value.trim().isEmpty) {
      return '-';
    }

    return '$value WIB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF8F4EF),

      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              margin:
                  const EdgeInsets.all(18),

              padding:
                  const EdgeInsets.symmetric(
                horizontal: 28,
                vertical: 24,
              ),

              decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(
                        30),

                gradient:
                    const LinearGradient(
                  begin:
                      Alignment.topLeft,
                  end: Alignment
                      .bottomRight,
                  colors: [
                    Color(0xFF6B350D),
                    Color(0xFF8B4B17),
                  ],
                ),
              ),

              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,

                    decoration:
                        BoxDecoration(
                      color: Colors.white
                          .withOpacity(
                              0.12),

                      shape:
                          BoxShape.circle,
                    ),

                    child: IconButton(
                      onPressed: () {
                        Navigator.pop(
                            context);
                      },

                      icon: const Icon(
                        Icons
                            .arrow_back_ios_new_rounded,
                        color:
                            Colors.white,
                        size: 20,
                      ),
                    ),
                  ),

                  const SizedBox(width: 18),

                  const Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Text(
                          'Jadwal Survei Saya',
                          style: TextStyle(
                            color:
                                Colors.white,
                            fontSize:
                                28,
                            fontWeight:
                                FontWeight
                                    .w900,
                          ),
                        ),

                        SizedBox(height: 6),

                        Text(
                          'Pantau status pengajuan survei properti Anda',
                          style: TextStyle(
                            color:
                                Colors.white70,
                            fontSize:
                                14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                color: surveyBrown,
                onRefresh: _load,

                child: _isLoading
                    ? const Center(
                        child:
                            CircularProgressIndicator(
                          color:
                              surveyBrown,
                        ),
                      )
                    : _error != null
                        ? ListView(
                            padding:
                                const EdgeInsets
                                    .all(20),
                            children: [
                              _DetailErrorCard(
                                message:
                                    _error!,
                                onRetry:
                                    _load,
                              ),
                            ],
                          )
                        : ListView(
                            padding:
                                const EdgeInsets
                                    .all(18),

                            children: [
                              // DETAIL CARD
                              Container(
                                padding:
                                    const EdgeInsets
                                        .all(22),

                                decoration:
                                    BoxDecoration(
                                  color:
                                      Colors.white,

                                  borderRadius:
                                      BorderRadius
                                          .circular(
                                              24),

                                  border:
                                      Border.all(
                                    color:
                                        const Color(
                                      0xFFE7D9CB,
                                    ),
                                  ),

                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors
                                          .black
                                          .withOpacity(
                                              0.03),
                                      blurRadius:
                                          20,
                                      offset:
                                          const Offset(
                                        0,
                                        8,
                                      ),
                                    ),
                                  ],
                                ),

                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                  children: [
                                    // TOP SECTION
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,

                                      children: [
                                        Expanded(
                                          child:
                                              Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment
                                                    .start,

                                            children: [
                                              Text(
                                                _survey!
                                                    .propertyTitle,

                                                style:
                                                    const TextStyle(
                                                  fontSize:
                                                      22,
                                                  fontWeight:
                                                      FontWeight
                                                          .w900,
                                                  color:
                                                      surveyInk,
                                                ),
                                              ),

                                              const SizedBox(
                                                  height:
                                                      10),

                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.location_on_outlined,
                                                    size:
                                                        17,
                                                    color:
                                                        surveyMuted,
                                                  ),

                                                  const SizedBox(
                                                      width:
                                                          6),

                                                  Expanded(
                                                    child:
                                                        Text(
                                                      _survey!.propertyLocation,
                                                      style:
                                                          const TextStyle(
                                                        color:
                                                            surveyMuted,
                                                        fontSize:
                                                            14,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),

                                        Container(
                                          padding:
                                              const EdgeInsets.symmetric(
                                            horizontal:
                                                20,
                                            vertical:
                                                10,
                                          ),

                                          decoration:
                                              BoxDecoration(
                                            color:
                                                const Color(
                                              0xFFFFE9A9,
                                            ),

                                            borderRadius:
                                                BorderRadius.circular(
                                                    50),
                                          ),

                                          child: Text(
                                            surveyStatusLabel(
                                              _survey!
                                                  .status,
                                            ),

                                            style:
                                                const TextStyle(
                                              color:
                                                  Color(
                                                0xFF8A6500,
                                              ),
                                              fontWeight:
                                                  FontWeight
                                                      .w800,
                                              fontSize:
                                                  13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(
                                        height: 24),

                                    // DATE TIME
                                    Row(
                                      children: [
                                        Expanded(
                                          child:
                                              _newInfoCard(
                                            icon:
                                                Icons.calendar_today_outlined,
                                            title:
                                                'Tanggal',
                                            value:
                                                _fmtLong(
                                              _survey!
                                                  .requestedDate,
                                            ),
                                          ),
                                        ),

                                        const SizedBox(
                                            width:
                                                16),

                                        Expanded(
                                          child:
                                              _newInfoCard(
                                            icon:
                                                Icons.schedule_outlined,
                                            title:
                                                'Jam',
                                            value:
                                                _fmtTime(
                                              _survey!
                                                  .requestedTime,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(
                                        height: 26),

                                    // PROGRESS
                                    Container(
                                      width: double
                                          .infinity,

                                      padding:
                                          const EdgeInsets.symmetric(
                                        horizontal:
                                            18,
                                        vertical:
                                            22,
                                      ),

                                      decoration:
                                          BoxDecoration(
                                        color:
                                            const Color(
                                          0xFFFBF7F2,
                                        ),

                                        borderRadius:
                                            BorderRadius.circular(
                                                22),

                                        border:
                                            Border.all(
                                          color:
                                              const Color(
                                            0xFFE9DDD0,
                                          ),
                                        ),
                                      ),

                                      child:
                                          SurveyProgressTracker(
                                        currentStatus:
                                            _survey!
                                                .status,
                                      ),
                                    ),

                                    const SizedBox(
                                        height: 22),

                                    // BUTTONS
                                    Row(
                                      children: [
                                        Expanded(
                                          child:
                                                SizedBox(
                                              height:
                                                  56,

                                              child:
                                                  OutlinedButton.icon(
                                                onPressed: () {
                                                  // Open the survey form prefilled so the user
                                                  // can resubmit / edit the requested schedule.
                                                  if (_survey == null) return;
                                                  Navigator.pushNamed(
                                                    context,
                                                    '/survey-form',
                                                    arguments: {
                                                      'propertyId': _survey!.propertyId,
                                                      'propertyTitle': _survey!.propertyTitle,
                                                      'surveyId': _survey!.id,
                                                      'requestedDate': _survey!.requestedDate,
                                                      'requestedTime': _survey!.requestedTime,
                                                      'notes': _survey!.notes,
                                                    },
                                                  );
                                                },

                                              icon:
                                                  const Icon(
                                                Icons.edit_calendar_outlined,
                                                size:
                                                    20,
                                              ),

                                              label:
                                                  const Text(
                                                'Ubah Jadwal',

                                                style:
                                                    TextStyle(
                                                  fontWeight:
                                                      FontWeight.w800,
                                                  fontSize:
                                                      15,
                                                ),
                                              ),

                                              style:
                                                  OutlinedButton.styleFrom(
                                                foregroundColor:
                                                    surveyBrown,

                                                side:
                                                    const BorderSide(
                                                  color:
                                                      surveyBrown,
                                                ),

                                                shape:
                                                    RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          16),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                        const SizedBox(
                                            width:
                                                16),

                                        Expanded(
                                          child:
                                              SizedBox(
                                            height:
                                                56,

                                            child:
                                                ElevatedButton.icon(
                                              onPressed:
                                                  // Allow cancellation only when survey is not confirmed/ongoing/completed
                                                  () {
                                                final status = parseSurveyStatus(_survey?.status);
                                                final canCancel = status == SurveyStatus.submitted || status == SurveyStatus.pendingConfirmation || status == SurveyStatus.unknown;
                                                if (!canCancel) {
                                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tidak dapat membatalkan setelah jadwal dikonfirmasi.')));
                                                  return;
                                                }

                                                _cancelSurvey();
                                              },

                                              icon:
                                                  const Icon(
                                                Icons.close_rounded,
                                                size:
                                                    20,
                                              ),

                                              label:
                                                  const Text(
                                                'Batalkan',

                                                style:
                                                    TextStyle(
                                                  fontWeight:
                                                      FontWeight.w800,
                                                  fontSize:
                                                      15,
                                                ),
                                              ),

                                              style:
                                                  ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    const Color(
                                                  0xFFC93535,
                                                ),

                                                foregroundColor:
                                                    Colors.white,

                                                elevation:
                                                    0,

                                                shape:
                                                    RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          16),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(
                                  height: 30),
                            ],
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// INFO CARD
// ═══════════════════════════════════════════════════════════════
Widget _newInfoCard({
  required IconData icon,
  required String title,
  required String value,
}) {
  return Container(
    padding:
        const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 16,
    ),

    decoration: BoxDecoration(
      color: const Color(0xFFFCF8F3),

      borderRadius:
          BorderRadius.circular(16),

      border: Border.all(
        color: const Color(0xFFE6D7C7),
      ),
    ),

    child: Row(
      children: [
        Icon(
          icon,
          size: 20,
          color:
              const Color(0xFFBF6D2A),
        ),

        const SizedBox(width: 12),

        Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color:
                    Color(0xFF777777),
              ),
            ),

            const SizedBox(height: 4),

            Text(
              value,
              style: const TextStyle(
                fontWeight:
                    FontWeight.w900,
                fontSize: 15,
                color:
                    Color(0xFF2D2D2D),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════════════
// STATUS LABEL
// ═══════════════════════════════════════════════════════════════
String surveyStatusLabel(dynamic status) {
  final text = status
      .toString()
      .toLowerCase();

  if (text.contains('pending')) {
    return 'Menunggu';
  }

  if (text.contains('confirmed')) {
    return 'Dikonfirmasi';
  }

  if (text.contains('progress')) {
    return 'Berlangsung';
  }

  if (text.contains('done')) {
    return 'Selesai';
  }

  return 'Menunggu';
}

// ═══════════════════════════════════════════════════════════════
// ERROR CARD
// ═══════════════════════════════════════════════════════════════
class _DetailErrorCard
    extends StatelessWidget {
  const _DetailErrorCard({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(24),

        border: Border.all(
          color: const Color(0xFFE6D7C7),
        ),
      ),

      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 54,
            color: Colors.red,
          ),

          const SizedBox(height: 18),

          Text(
            message,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 22),

          ElevatedButton(
            onPressed: onRetry,

            child:
                const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// SURVEY PROGRESS TRACKER
// ═══════════════════════════════════════════════════════════════
class SurveyProgressTracker
    extends StatelessWidget {
  const SurveyProgressTracker({
    super.key,
    required this.currentStatus,
  });

  final dynamic currentStatus;

  @override
  Widget build(BuildContext context) {
    final status =
        currentStatus.toString().toLowerCase();

    int currentStep = 1;

    if (status.contains('pending')) {
      currentStep = 2;
    } else if (status.contains('confirmed')) {
      currentStep = 3;
    } else if (status.contains('progress')) {
      currentStep = 4;
    } else if (status.contains('done')) {
      currentStep = 5;
    }

    final steps = [
      'Pengajuan',
      'Menunggu',
      'Dikonfirmasi',
      'Berlangsung',
      'Selesai',
    ];

    return Row(
      children: List.generate(
        steps.length,
        (index) {
          final step =
              index + 1;

          final active =
              step <= currentStep;

          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 34,
                        height: 34,

                        decoration:
                            BoxDecoration(
                          shape:
                              BoxShape.circle,

                          color: active
                              ? const Color(
                                  0xFF23A35A,
                                )
                              : Colors.white,

                          border: Border.all(
                            color: active
                                ? const Color(
                                    0xFF23A35A,
                                  )
                                : const Color(
                                    0xFFD8CEC3,
                                  ),
                            width: 2,
                          ),
                        ),

                        child: Icon(
                          active
                              ? Icons.check
                              : Icons.circle,

                          size:
                              active ? 16 : 8,

                          color: active
                              ? Colors.white
                              : const Color(
                                  0xFFD8CEC3,
                                ),
                        ),
                      ),

                      const SizedBox(
                          height: 10),

                      Text(
                        steps[index],

                        textAlign:
                            TextAlign.center,

                        style:
                            TextStyle(
                          fontSize: 11,

                          fontWeight:
                              FontWeight.w700,

                          color: active
                              ? const Color(
                                  0xFF16924C,
                                )
                              : const Color(
                                  0xFFA89C90,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (index !=
                    steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 3,

                      margin:
                          const EdgeInsets.only(
                        bottom: 30,
                      ),

                      decoration:
                          BoxDecoration(
                        color: active
                            ? const Color(
                                0xFF23A35A,
                              )
                            : const Color(
                                0xFFE0D6CA,
                              ),

                        borderRadius:
                            BorderRadius.circular(
                                20),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}