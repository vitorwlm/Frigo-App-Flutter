// * NOTIFICAÇÕES — avisos que aparecem no telemóvel, mesmo com a app fechada.
// * Três tipos (cada um no seu canal, para se poderem desligar à parte nas
// * definições do Android):
// *   1. Resumo diário às 18:00 — o que expira nos próximos dias + receita
// *   2. Validade — um aviso por alimento, X dias antes (Definições → Avisos)
// *   3. Frigorífico — temperatura alta, humidade alta, porta aberta
// * Os dois primeiros são AGENDADOS: a app calcula agora quando devem
// * aparecer e o Android mostra-os na hora certa, mesmo com a app fechada.
// * O 3.º só funciona com a app aberta ou em segundo plano, porque depende
// * das leituras que chegam pelo Realtime.

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdados;
import 'package:timezone/timezone.dart' as tz;

import '../models/item.dart';

final FlutterLocalNotificationsPlugin _plugin =
    FlutterLocalNotificationsPlugin();

// ? false até o iniciarNotificacoes() correr. Nos testes nunca corre, por
// ? isso as funções daqui não fazem nada (o plugin não existe nos testes)
bool _pronto = false;

// ? ids das notificações agendadas da última vez, para as cancelar antes de
// ? agendar outra vez (assim não ficam avisos de alimentos que já acabaram)
final Set<int> _agendadas = {};

// ? ids fixos dos avisos do frigorífico: o mesmo id substitui o anterior
// ? em vez de encher a barra de notificações
const int idTemperatura = 1;
const int idHumidade = 2;
const int idPorta = 3;

const NotificationDetails _resumo = NotificationDetails(
  android: AndroidNotificationDetails(
    'resumo',
    'Resumo diário',
    channelDescription: 'O que expira em breve e a receita do dia, às 18:00',
  ),
);

const NotificationDetails _validade = NotificationDetails(
  android: AndroidNotificationDetails(
    'validade',
    'Validades',
    channelDescription: 'Alimentos a chegar ao fim da validade',
    importance: Importance.high,
    priority: Priority.high,
  ),
);

const NotificationDetails _frigorifico = NotificationDetails(
  android: AndroidNotificationDetails(
    'frigorifico',
    'Frigorífico',
    channelDescription: 'Temperatura alta, humidade alta e porta aberta',
    importance: Importance.max,
    priority: Priority.high,
  ),
);

// * Chamado uma vez no main(), antes de abrir a app
Future<void> iniciarNotificacoes() async {
  if (kIsWeb) return;
  // ? o agendamento precisa de saber o fuso horário: a app é para Portugal
  tzdados.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Europe/Lisbon'));
  // ? ícone pequeno da notificação = o ícone da app
  const InitializationSettings definicoes = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
  );
  await _plugin.initialize(settings: definicoes);
  // ! no Android 13+ é preciso pedir licença para mostrar notificações
  await _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.requestNotificationsPermission();
  _pronto = true;
}

// ? só o dia, sem horas (senão às 23h o "amanhã" dava 0 dias)
DateTime _soDia(DateTime d) => DateTime(d.year, d.month, d.day);

// ? "2 dias", "amanhã", "hoje" para o texto das notificações
String _quando(int dias) {
  if (dias <= 0) return 'hoje';
  if (dias == 1) return 'amanhã';
  return 'em $dias dias';
}

// ? Hora do dia (ex.: '18:00') num certo dia, já no fuso de Lisboa
tz.TZDateTime _naHora(DateTime dia, String hora) {
  final partes = hora.split(':');
  return tz.TZDateTime(
    tz.local,
    dia.year,
    dia.month,
    dia.day,
    int.parse(partes[0]),
    int.parse(partes[1]),
  );
}

Future<void> _agendar(
  int id,
  tz.TZDateTime quando,
  String titulo,
  String texto,
  NotificationDetails tipo,
) async {
  await _plugin.zonedSchedule(
    id: id,
    scheduledDate: quando,
    notificationDetails: tipo,
    // ? inexact = o Android pode atrasar uns minutos para poupar bateria,
    // ? mas não precisa da licença de "alarmes exatos"
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    title: titulo,
    body: texto,
  );
  _agendadas.add(id);
}

// * Volta a agendar o resumo e os avisos de validade. Chamado pelo
// * frigorifico sempre que os alimentos ou as Definições mudam
Future<void> reagendar({
  required List<Item> itens,
  required int diasAviso,
  required bool resumoDiario,
  required String horaResumo,
  String? receitaDoDia,
}) async {
  if (!_pronto) return;
  // ! o _agendadas perde-se quando a app fecha, por isso também pergunto ao
  // ! Android o que ainda está agendado: senão ficavam avisos de alimentos
  // ! que já saíram. Os ids do frigorífico (1 a 3) não são agendados
  final pendentes = await _plugin.pendingNotificationRequests();
  for (final p in pendentes) {
    if (p.id >= 1000) await _plugin.cancel(id: p.id);
  }
  _agendadas.clear();

  final agora = tz.TZDateTime.now(tz.local);
  final hoje = DateTime(agora.year, agora.month, agora.day);
  // ? só o que ainda está no frigorífico
  final emCasa = itens
      .where((i) => i.local == Local.frigorifico && i.quantidade > 0)
      .toList();

  // ? 1. Resumo diário: um por dia, para os próximos 7 dias. Cada um já leva
  // ? o texto desse dia (o Android não corre código na hora de mostrar)
  if (resumoDiario) {
    for (int d = 0; d < 7; d++) {
      final dia = hoje.add(Duration(days: d));
      final quando = _naHora(dia, horaResumo);
      if (quando.isBefore(agora)) continue;
      // ? quantos dias faltam a contar desse dia, não de hoje
      final List<String> aExpirar = [];
      for (final i in emCasa) {
        final int faltam = _soDia(i.validade).difference(dia).inDays;
        if (faltam >= 0 && faltam <= diasAviso) {
          aExpirar.add('${i.nome} (${_quando(faltam)})');
        }
      }
      // ? dia sem nada a expirar: não incomoda
      if (aExpirar.isEmpty) continue;
      final receita = d == 0 && receitaDoDia != null
          ? ' Receita do dia: $receitaDoDia.'
          : '';
      await _agendar(
        1000 + d,
        quando,
        aExpirar.length == 1
            ? '1 alimento a acabar'
            : '${aExpirar.length} alimentos a acabar',
        '${aExpirar.join(', ')}.$receita',
        _resumo,
      );
    }
  }

  // ? 2. Validade: um aviso por alimento, às 10:00 do dia em que faltam
  // ? diasAviso dias. Se esse dia já passou, o resumo das 18h trata dele
  for (final i in emCasa) {
    final diaAviso = _soDia(i.validade).subtract(Duration(days: diasAviso));
    final quando = _naHora(diaAviso, '10:00');
    if (quando.isBefore(agora)) continue;
    // ? id a partir do id do Supabase, para cada alimento ter o seu
    final int numero = int.tryParse(i.id) ?? i.id.hashCode.abs();
    await _agendar(
      10000 + numero % 100000,
      quando,
      '${i.nome} expira ${_quando(diasAviso)}',
      'Usa-o primeiro ou abre o Frigu para ver uma receita.',
      _validade,
    );
  }
}

// * Aviso imediato do frigorífico (temperatura, humidade, porta)
Future<void> avisarAgora(int id, String titulo, String texto) async {
  if (!_pronto) return;
  await _plugin.show(
    id: id,
    title: titulo,
    body: texto,
    notificationDetails: _frigorifico,
  );
}

// * Ao terminar sessão: nada de avisos da conta anterior
Future<void> cancelarTudo() async {
  if (!_pronto) return;
  await _plugin.cancelAll();
  _agendadas.clear();
}
