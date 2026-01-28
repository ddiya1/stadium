import 'package:flutter/material.dart';
import 'package:matchmanager/match_provider.dart';
import 'package:provider/provider.dart';

class AddMatchScreen extends StatefulWidget {
  final DateTime initialDate;
  final int? initialHour;
  final FootballMatch? editingmatch;

  AddMatchScreen({
    required this.initialDate,
    this.initialHour,
    this.editingmatch,
  });

  @override
  _AddMatchScreenState createState() => _AddMatchScreenState();
}

class _AddMatchScreenState extends State<AddMatchScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _phone;
  late int _startHour;
  int _duration = 1;

  @override
  void initState() {
    super.initState();
    _startHour = widget.initialHour ?? 18;
    _duration = widget.editingmatch?.durationInHours ?? 1;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MatchProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text(provider.t('new_booking'))),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: widget.editingmatch?.delegateName,
                decoration: InputDecoration(
                  labelText: provider.t('name'),
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                style: TextStyle(fontSize: 18),
                validator: (v) => v!.isEmpty ? provider.t('error_name') : null,
                onSaved: (v) => _name = v!,
              ),
              SizedBox(height: 20),
              TextFormField(
                initialValue: widget.editingmatch?.phoneNumber,
                decoration: InputDecoration(
                  labelText: provider.t('phone'),
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                style: TextStyle(fontSize: 18),
                validator: (v) => v!.isEmpty ? provider.t('error_phone') : null,
                onSaved: (v) => _phone = v!,
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _startHour,
                      decoration: InputDecoration(
                        labelText: provider.t('start_time'),
                        border: OutlineInputBorder(),
                      ),
                      items: List.generate(16, (index) => index + 8).map((h) {
                        return DropdownMenuItem(
                          value: h,
                          child: Text(
                            "$h:00",
                            textDirection: TextDirection.ltr,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _startHour = val!),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _duration,
                      decoration: InputDecoration(
                        labelText: provider.t('duration'),
                        border: OutlineInputBorder(),
                      ),
                      items: [1, 2, 3].map((h) {
                        return DropdownMenuItem(
                          value: h,
                          child: Text("$h ${provider.t('hours')}"),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _duration = val!),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 40),
              SizedBox(
                height: 60,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[800],
                  ),
                  icon: Icon(Icons.save, size: 28, color: Colors.white),
                  label: Text(
                    provider.t('save_btn'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      if (widget.editingmatch == null) {
                        final newMatch = FootballMatch(
                          delegateName: _name,
                          phoneNumber: _phone,
                          date: widget.initialDate,
                          startHour: _startHour,
                          durationInHours: _duration,
                        );
                        provider.addMatch(newMatch);
                      } else {
                        provider.editMatch(widget.editingmatch!.copyWith());
                      }
                      Navigator.pop(context);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
