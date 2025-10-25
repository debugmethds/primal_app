import 'package:flutter/material.dart';
import 'package:primal_app/ProjectStructure/TextLabelPrimary.dart';

import '../../ProjectStructure/Spacers.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final List<StatusTimelineModel> statusTimelineData = [
    StatusTimelineModel(
      title: "Issue Created",
      description: "Initial inspection report created by Dig 2",
      timestamp: "2025-08-25 15:38:50",
      type: "Created",
    ),
    StatusTimelineModel(
      title: "Under Review",
      description: "Status changed to under review",
      timestamp: "2025-08-25 15:39:15",
      type: "UnderReview",
    ),
  ];
  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                  Icons.photo_library_outlined
              ),
              hSpacer(4),
              const TextLabelSemiBold(labelText: "Activity Timeline"),
            ],
          ),
          vSpacer(20),
          Container(
            decoration: BoxDecoration(
              color: Color(0XFF22C55E),
              borderRadius: BorderRadius.circular(18),

            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 24),
              margin: const EdgeInsets.only(left: 6),
              decoration: BoxDecoration(
                color: Color(0XFFF0FDF4),
                borderRadius: BorderRadius.circular(12),

              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.warning_amber_outlined, color: Colors.red),
                      SizedBox(width: 8),
                      TextLabelMedium(
                        labelText: "Critical Issue Detected",

                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      text: "Observation: ",
                      style: TextStyle(color: Colors.black,
                          fontSize: 16,fontWeight: FontWeight.w400,height: 24/16
                      ),
                      children: [
                        TextSpan(
                          text: "not working",
                          style: TextStyle(color: Color(0XFFDC2626),
                              fontSize: 16,fontWeight: FontWeight.w600,height: 24/16),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          vSpacer(20),
          Container(
            decoration: BoxDecoration(
              color: Color(0XFFE34C23),
              borderRadius: BorderRadius.circular(18),

            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 24),
              margin: const EdgeInsets.only(left: 6),
              decoration: BoxDecoration(
                color: Color(0XFFFEE2E2),
                borderRadius: BorderRadius.circular(12),

              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.warning_amber_outlined, color: Colors.red),
                      SizedBox(width: 8),
                      TextLabelMedium(
                        labelText: "Critical Issue Detected",

                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      text: "Observation: ",
                      style: TextStyle(color: Colors.black,
                          fontSize: 16,fontWeight: FontWeight.w400,height: 24/16
                      ),
                      children: [
                        TextSpan(
                          text: "not working",
                          style: TextStyle(color: Color(0XFFDC2626),
                              fontSize: 16,fontWeight: FontWeight.w600,height: 24/16),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      )
    );
  }
}

class StatusTimelineModel {
  final String title;
  final String description;
  final String timestamp;
  final String type;


  StatusTimelineModel({
    required this.title,
    required this.description,
    required this.timestamp,
    required this.type,
  });
}
