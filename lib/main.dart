import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:dotted_line/dotted_line.dart';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

double minWeight = 68; // can be dynamic
double maxWeight = 70; // can be dynamic
int horizontalLines = 4; // number of lines including min and max
double interval = (maxWeight - minWeight) / (horizontalLines - 1);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  bool hasNotification = false;

  int weightCounter = 91; // start after last placeholder e

  // 1. Weight data for the chart
  List<FlSpot> weightData = [
    FlSpot(0, 70),
    FlSpot(30, 69.5),
    FlSpot(60, 68.5),
    FlSpot(90, 68),
  ];

  // 2. Sleep data (last 7 days)
  List<int> sleepData = [8, 6, 7, 5, 9, 6, 8]; // hours


  // 4. Calories consumed
  double caloriesConsumed = 760.0;
  double caloriesGoal = 2760; // for example

  double get caloriesProgress => (caloriesConsumed / caloriesGoal).clamp(0.0, 1.0);

  double waterIntake = 4.0;

  double waterGoal = 8.0; // for example

  double get waterProgress => (waterIntake / waterGoal).clamp(0.0, 1.0);

  void _startNewDay() {
    setState(() {
      waterIntake = 0.0;
      caloriesConsumed = 0.0;
      sleepData = List.filled(7, 0); // optional reset
      // You can also shift weightData or create a new day entry.
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("New day started!")),
    );
  }

  Widget waterLabel(String time, String amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          time,
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
        Text(
          amount,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [
                  Color(0xFFF0B7FF), // soft pink-lavender start
                  Color(0xFFE6A4F4), // pinkish middle tone
                  Color(0xFFD7A0FF), // pink-purple end
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(Rect.fromLTWH(0, 0, 200, 70)),
          ),
        ),
      ],
    );
  }

  Widget intakeCircle(bool current, String time) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: current
                  ? [
                Color(0xFFCC75FF),
                Color(0xFFB65DF2),
                Color(0xFF9B50E9),
              ]
                  : [
                Color(0xFFF0B7FF),
                Color(0xFFE6A4F4),
                Color(0xFFD7A0FF),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              if (current)
                BoxShadow(
                  color: Color(0xFFF0B7FF),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget dottedLineWater() {
    return DottedLine(
      direction: Axis.vertical,
      lineLength: 20,
      lineThickness: 1.5,
      dashLength: 3.0,
      dashColor: Color(0xFFE4C6F7),
      dashGapLength: 4.0,
    );
  }

  void _showLogOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Log Entry",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // --- Existing log options ---
              ListTile(
                leading: const Icon(Icons.monitor_weight),
                title: const Text("Weight"),
                onTap: () {
                  Navigator.pop(context);
                  _logItem("Weight");
                },
              ),
              ListTile(
                leading: const Icon(Icons.local_drink),
                title: const Text("Water Intake"),
                onTap: () {
                  Navigator.pop(context);
                  _logItem("Water Intake");
                },
              ),
              ListTile(
                leading: const Icon(Icons.bedtime),
                title: const Text("Sleep"),
                onTap: () {
                  Navigator.pop(context);
                  _logItem("Sleep");
                },
              ),
              ListTile(
                leading: const Icon(Icons.local_fire_department),
                title: const Text("Calories"),
                onTap: () {
                  Navigator.pop(context);
                  _logItem("Calories");
                },
              ),

              const Divider(),

              // --- New Day option ---
              ListTile(
                leading: const Icon(Icons.wb_sunny_outlined, color: Colors.blueAccent),
                title: const Text(
                  "New Day",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _startNewDay();
                },
              ),
            ],
          ),
        );
      },
    );
  }


  void _logItem(String type) {
    showDialog(
      context: context,
      builder: (context) {
        TextEditingController controller = TextEditingController();

        String label;
        TextInputType inputType = TextInputType.text;

        switch (type) {
          case "Weight":
            label = "Enter your weight (kg)";
            inputType = TextInputType.number;
            break;
          case "Water Intake":
            label = "Enter amount of water (ml)";
            inputType = TextInputType.number;
            break;
          case "Sleep":
            label = "Enter hours slept";
            inputType = TextInputType.numberWithOptions(decimal: true);
            break;
          case "Calories":
            label = "Enter calories consumed";
            inputType = TextInputType.number;
            break;
          default:
            label = "";
        }

        return AlertDialog(
          title: Text("Log $type"),
          content: TextField(
            controller: controller,
            keyboardType: inputType,
            decoration: InputDecoration(labelText: label),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  double value = double.tryParse(controller.text) ?? 0;

                  switch (type) {
                    case "Weight":
                      double value = double.tryParse(controller.text) ?? 0;

                      // Add new weight at next X
                      weightData.add(FlSpot(weightCounter.toDouble(), value));
                      weightCounter++;

                      // Keep last 90 points, but never remove placeholders (x < 91)
                      while (weightData.length > 90 && weightData.first.x >= 91) {
                        weightData.removeAt(0);
                      }

                      // Update min/max for chart scaling dynamically
                      double padding = 0.5;
                      double currentMin = weightData.map((e) => e.y).reduce(min);
                      double currentMax = weightData.map((e) => e.y).reduce(max);

                      // Ensure min/max never go below/above placeholder range
                      minWeight = min(currentMin, 68) - padding;
                      maxWeight = max(currentMax, 70) + padding;
                      interval = (maxWeight - minWeight) / (horizontalLines - 1);
                      break;
                    case "Water Intake":
                      waterIntake += value / 1000; // convert ml to liters
                      break;
                    case "Sleep":
                      if (sleepData.length >= 7) sleepData.removeAt(0); // keep last 7 days
                      sleepData.add(value.toInt());
                      break;
                    case "Calories":
                      caloriesConsumed += value; // <-- increment instead of replace
                      break;
                  }
                });
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }



  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: SafeArea(
        child: Container(
          color: const Color(0xFFF7F7F7),
          child: Padding(
            padding: const EdgeInsets.all(30.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 👤 Welcome Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Welcome Back",
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          "Ralph Ganzon",
                          style: GoogleFonts.poppins(
                            fontSize: 25,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Stack(
                      children: [
                        IconButton(
                          icon: Image.asset(
                            'assets/notification.png',
                            width: 30,
                            height: 30,
                          ),
                          onPressed: () {
                            setState(() {
                              hasNotification = !hasNotification;
                            });
                          },
                        ),
                        if (hasNotification)
                          Positioned(
                            right: 15,
                            top: 10,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  width: 1,
                                  color: Colors.white,
                                ),
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 📊 Weight Chart
                Container(
                  height: 320,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEAF0FE), Color(0xFFE9EDFF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Chart Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Weight",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  "Last 90 days",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w300,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: Text(
                                "+",
                                style: GoogleFonts.poppins(fontSize: 25),
                              ),
                              onPressed: () {
                                print("Increment Weight");
                              },
                            ),
                          ],
                        ),

                        // Chart
                        SizedBox(
                          height: 200,
                          width: double.infinity,
                          child: LineChart(
                            LineChartData(
                              minX: weightData.isEmpty ? 0 : weightData.first.x,
                              maxX: weightData.isEmpty ? 89 : weightData.last.x,
                              minY: minWeight,
                              maxY: maxWeight,
                              borderData: FlBorderData(show: false),
                              gridData: FlGridData(
                                drawVerticalLine: false,
                                drawHorizontalLine: true,
                                getDrawingHorizontalLine: (value) => const FlLine(
                                  color: Color(0x809CB0FD),
                                  strokeWidth: 2,
                                ),
                                checkToShowHorizontalLine: (value) {
                                  if ((value - minWeight) % interval == 0 ||
                                      value == minWeight ||
                                      value == maxWeight) {
                                    return true;
                                  }
                                  return false;
                                },
                              ),
                              titlesData: FlTitlesData(
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: 30,
                                    getTitlesWidget: (value, meta) {
                                      switch (value.toInt()) {
                                        case 0:
                                          return const Text('1');
                                        case 30:
                                          return const Text('30');
                                        case 60:
                                          return const Text('60');
                                        case 90:
                                          return const Text('90');
                                        default:
                                          return const Text('');
                                      }
                                    },
                                  ),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: interval,
                                    reservedSize: 40,
                                    getTitlesWidget: (value, meta) =>
                                        Text(value.toStringAsFixed(1)),
                                  ),
                                ),
                                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              ),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: weightData,
                                  isCurved: true,
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF9CB0FD),
                                      Color(0xFF5D82F8),
                                    ],
                                  ),
                                  barWidth: 3,
                                  isStrokeCapRound: true,
                                  dotData: FlDotData(show: true),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0x809CB0FD),
                                        Color(0x805D82F8),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 💧 Second Row (Water, Calories, Sleep)
                SizedBox(
                  height: 320,
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Water Intake
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Colors.white,
                        ),
                        height: double.infinity,
                        width: MediaQuery.of(context).size.width * 0.4,
                        child: Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              RotatedBox(
                                quarterTurns: -1,
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 25,
                                  child: Stack(
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                      ),
                                      FractionallySizedBox(
                                        alignment: Alignment.centerLeft,
                                        widthFactor: waterProgress, // dynamically shows how full the bar is
                                        child: Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                Color(0xFFBAAAF9),
                                                Color(0xFFB4BDFD),
                                                Color(0xFFB3BFFD),
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Water Intake",
                                      style: GoogleFonts.poppins(
                                          fontSize: 14, fontWeight: FontWeight.w500)),
                                  const SizedBox(height: 5),
                                  Text(
                                    "${waterIntake.toStringAsFixed(1)} Liters",
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      foreground: Paint()
                                        ..shader = const LinearGradient(
                                          colors: [
                                            Color(0xFFD4DBFF),
                                            Color(0xFF8C9BFF),
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ).createShader(Rect.fromLTWH(0, 0, 200, 70)),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text("Real Time updates",
                                      style: GoogleFonts.poppins(
                                          fontSize: 12, color: Colors.black54)),
                                  const SizedBox(height: 5),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Column(
                                        children: [
                                          intakeCircle(false, '6am - 8am'),
                                          const SizedBox(height: 5),
                                          dottedLineWater(),
                                          const SizedBox(height: 5),
                                          intakeCircle(false, '8am - 10am'),
                                          const SizedBox(height: 5),
                                          dottedLineWater(),
                                          const SizedBox(height: 5),
                                          intakeCircle(false, '10am - 12pm'),
                                          const SizedBox(height: 5),
                                          dottedLineWater(),
                                          const SizedBox(height: 5),
                                          intakeCircle(false, '12pm - 2pm'),
                                          const SizedBox(height: 5),
                                          dottedLineWater(),
                                          const SizedBox(height: 5),
                                          intakeCircle(true, '2pm - now'),
                                        ],
                                      ),
                                      const SizedBox(width: 10),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          waterLabel('6am-8am', '600ml'),
                                          const SizedBox(height: 5),
                                          waterLabel('9am-11am', '500ml'),
                                          const SizedBox(height: 5),
                                          waterLabel('11am-2pm', '1000ml'),
                                          const SizedBox(height: 8),
                                          waterLabel('2pm-4pm', '700ml'),
                                          const SizedBox(height: 9),
                                          waterLabel('4pm-now', '900ml')
                                        ],
                                      )
                                    ],
                                  )
                                ],
                              )
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(width: 20),

                      // Calories + Sleep
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Colors.white,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Sleep",
                                          style: GoogleFonts.poppins(
                                              fontSize: 12, fontWeight: FontWeight.w500)),
                                      const SizedBox(height: 2),
                                      Text(
                                        "Last 7 days",
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          foreground: Paint()
                                            ..shader = const LinearGradient(
                                              colors: [
                                                Color(0xFFD4DBFF),
                                                Color(0xFF8C9BFF),
                                              ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ).createShader(Rect.fromLTWH(0, 0, 200, 70)),
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Expanded(
                                        child: Center(
                                          child: SizedBox(
                                            width: double.infinity,
                                            height: 100,
                                            child: CustomPaint(
                                              painter: _SleepGradientBarChartPainterWithNumbers(sleepData),
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),
                            Expanded(
                              flex: 4,
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Colors.white,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Calories",
                                          style: GoogleFonts.poppins(
                                              fontSize: 12, fontWeight: FontWeight.w500)),
                                      const SizedBox(height: 2),
                                      ShaderMask(
                                        shaderCallback: (bounds) => const LinearGradient(
                                          colors: [Color(0xFFD4DBFF), Color(0xFF8C9BFF)],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
                                        child: Text(
                                          "${caloriesConsumed.toStringAsFixed(0)} kCal",
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white, // actual color is overridden by shader
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Expanded(
                                        child: Center(
                                          child: SizedBox(
                                            width: 100,
                                            height: 100,
                                            child: CustomPaint(
                                              painter: _CircularProgressPainter(caloriesProgress),
                                              child: Center(
                                                child: Text(
                                                  "${(caloriesGoal - caloriesConsumed).clamp(0, caloriesGoal).toStringAsFixed(0)} kCal left",
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.black87,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),

                          ],
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showLogOptions(context);
        },
        backgroundColor: const Color(0xFF5D82F8), // Keep the same button color
        child: const Icon(
          Icons.add,
          size: 32,
          color: Colors.white, // Icon color changed to white
        ),
      ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double progress;

  _CircularProgressPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    double strokeWidth = 8;
    double radius = (size.width / 2 - strokeWidth / 2) * 0.8; // smaller circle
    Offset center = Offset(size.width / 2, size.height / 2);

    // Draw center gradient
// Draw center gradient (left to right)
    Rect centerRect = Rect.fromCircle(center: center, radius: radius);
    Paint centerPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF9AC3FE), // soft blue-lavender (left)
          Color(0xFF92A5FD), // deeper lavender (right)
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(centerRect);

    canvas.drawCircle(center, radius * 0.75, centerPaint); // inner gradient circle
    // inner gradient circle

    // Draw background circle
    Paint backgroundPaint = Paint()
      ..color = Colors.grey[200]!
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, backgroundPaint);

    // Draw progress circle
    Rect rect = Rect.fromCircle(center: center, radius: radius);
    Paint progressPaint = Paint()
      ..shader = const SweepGradient(
        startAngle: -pi / 2,
        endAngle: 3 * pi / 2,
        colors: [
          Color(0xFFBAA7F8), // pinkish-purple start
          Color(0xFFB3B9FC), // middle
          Color(0xFFAEBCFD), // end
        ],
      ).createShader(rect)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;


    double sweepAngle = 2 * pi * progress;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -pi / 2,
        sweepAngle, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Painter without numbers
class _SleepGradientBarChartPainter extends CustomPainter {
  final List<double> sleepData; // <-- pass dynamic data

  _SleepGradientBarChartPainter(this.sleepData);

  @override
  void paint(Canvas canvas, Size size) {
    final barWidth = size.width / (sleepData.length * 2 - 1);

    for (int i = 0; i < sleepData.length; i++) {
      final x = i * barWidth * 2;
      final barHeight = sleepData[i] * size.height;

      Rect rect = Rect.fromLTWH(x, size.height - barHeight, barWidth, barHeight);

      Paint paint = Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFD4DBFF),
            Color(0xFF8C9BFF),
          ],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ).createShader(rect);

      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Painter with numbers
class _SleepGradientBarChartPainterWithNumbers extends CustomPainter {
  final List<int> sleepData; // <-- pass dynamic data
  final int maxSleep;

  _SleepGradientBarChartPainterWithNumbers(this.sleepData, {this.maxSleep = 10});

  @override
  void paint(Canvas canvas, Size size) {
    final barWidth = size.width / (sleepData.length * 2 - 1);

    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    for (int i = 0; i < sleepData.length; i++) {
      final x = i * barWidth * 2;
      final barHeight = (sleepData[i] / maxSleep) * size.height;

      // Draw bar
      Rect rect = Rect.fromLTWH(x, size.height - barHeight, barWidth, barHeight);
      Paint paint = Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFD4DBFF), Color(0xFF8C9BFF)],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ).createShader(rect);

      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)), paint);

      // Draw numbers above bars
      String valueText = sleepData[i].toString();
      textPainter.text = TextSpan(
        text: valueText,
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout(minWidth: barWidth, maxWidth: barWidth);
      textPainter.paint(canvas, Offset(x, size.height - barHeight - 18));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}