import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'result_screen.dart';

class QuestionScreen extends StatefulWidget {
  final int level;

  const QuestionScreen({super.key, required this.level});

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  int time = 20;
  int questionNumber = 0;
  List<String> operators = [];
  int number1 = 0;
  int number2 = 0;
  String operator = '';
  List<String> answers = [];
  int correct = 0;
  int incorrect = 0;

  void nextQuestion() {
    setState(() {
      if (widget.level == 1) {
        operators = ['+', '–'];
      } else if (widget.level == 2) {
        operators = ['×', '÷'];
      } else {
        operators = ['+', '–', '×', '÷'];
      }
      questionNumber++;
      widget.level == 3
          ? number1 = Random().nextInt(19) + 1
          : number1 = Random().nextInt(9) + 1;
      widget.level == 3
          ? number2 = Random().nextInt(19) + 1
          : number2 = Random().nextInt(9) + 1;
      operator = operators[Random().nextInt(operators.length)];
      checkQuestion();
      getAnswers();
    });
  }

  void checkQuestion() {
    if ((operator == '÷' && number1 % number2 != 0) ||
        (operator == '–' && number1 <= number2)) {
      widget.level == 3
          ? number1 = Random().nextInt(19) + 1
          : number1 = Random().nextInt(9) + 1;
      widget.level == 3
          ? number2 = Random().nextInt(19) + 1
          : number2 = Random().nextInt(9) + 1;
      operator = operators[Random().nextInt(operators.length)];
      checkQuestion();
    }
  }

  void getAnswers() {
    answers = List.generate(
      4,
      (index) => (Random().nextInt(19) + 1).toString(),
    );
    switch (operator) {
      case '+':
        answers[0] = (number1 + number2).toString();
      case '–':
        answers[0] = (number1 - number2).toString();
      case '×':
        answers[0] = (number1 * number2).toString();
      case '÷':
        answers[0] = (number1 ~/ number2).toString();
    }
    for (int i = 0; i < answers.length; i++) {
      for (int j = 0; j < answers.length; j++) {
        if (i != j && answers[i] == answers[j]) {
          getAnswers();
          break;
        }
      }
    }
    answers.shuffle();
  }

  void buttonPressed(String answer) {
    setState(() {
      time = 20;
      checkAnswer(answer);
      nextQuestion();
      isQuizEnded();
    });
  }

  void checkAnswer(String answer) {
    int correctAnswer = 0;
    switch (operator) {
      case '+':
        correctAnswer = number1 + number2;
      case '–':
        correctAnswer = number1 - number2;
      case '×':
        correctAnswer = number1 * number2;
      case '÷':
        correctAnswer = number1 ~/ number2;
    }
    if (answer == '$correctAnswer') {
      correct++;
    } else {
      incorrect++;
    }
  }

  void isQuizEnded() {
    if (questionNumber > 10) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            correct: correct,
            incorrect: incorrect,
            level: widget.level,
          ),
        ),
      );
    }
  }

  void startTimer() {
    Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (time == 0) {
          timer.cancel();
          time = 20;
          startTimer();
          nextQuestion();
          incorrect++;
          isQuizEnded();
        } else {
          time--;
        }
      });
    });
  }

  @override
  void initState() {
    super.initState();
    startTimer();
    nextQuestion();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back, color: Colors.white, size: 30),
        ),
        automaticallyImplyLeading: false,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              height: MediaQuery.sizeOf(context).height / 4,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Color(0xFFD014FF),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment(0, -0.5),
            child: Container(
              width: MediaQuery.sizeOf(context).width / 1.5,
              height: MediaQuery.sizeOf(context).height / 5,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFFFBECFF),
                    blurRadius: 4,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    alignment: Alignment.center,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.scale(
                          scale: 1.25,
                          child: CircularProgressIndicator(
                            value: time / 20,
                            color: Color(0xFFAC00D7),
                            strokeWidth: 4,
                          ),
                        ),
                        Text(
                          '$time',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFAC00D7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Question $questionNumber/10',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFAC00D7),
                    ),
                  ),
                  Text(
                    '$number1 $operator $number2 = ?',
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF2B262D),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment(0, 0.5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                answerButton(answer: answers[0]),
                const SizedBox(height: 25),
                answerButton(answer: answers[1]),
                const SizedBox(height: 25),
                answerButton(answer: answers[2]),
                const SizedBox(height: 25),
                answerButton(answer: answers[3]),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: MediaQuery.sizeOf(context).height / 15,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Color(0xFFD014FF).withValues(alpha: 0.6),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget answerButton({required String answer}) {
    return OutlinedButton(
      onPressed: () {
        buttonPressed(answer);
      },
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(285, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        side: BorderSide(color: Color(0xFFA42FC1), width: 2),
      ),
      child: Text(
        answer,
        style: GoogleFonts.dmSans(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: Color(0xFF2B262D),
        ),
      ),
    );
  }
}
