class PreguntaModel {
  final int idPregunta;
  final String pregunta;
  final double pesoItem;
  final int idDimension;
  final String nombreDimension;

  final String labelVerdadero;
  final String labelFalso;

  PreguntaModel({
    required this.idPregunta,
    required this.pregunta,
    required this.idDimension,
    required this.nombreDimension,
    required this.pesoItem,
    this.labelVerdadero = 'SI',
    this.labelFalso = 'NO',
  });

  factory PreguntaModel.fromJson(Map<String, dynamic> json) {
  return PreguntaModel(
    // 1. Usa num y toInt() para evitar errores si el JSON trae el ID como float por accidente
    idPregunta: (json['id_pregunta'] as num?)?.toInt() ?? 0, 
    
    pregunta: json['pregunta']?.toString() ?? '', 
    
    // 2. Mantén el tryParse pero asegúrate de manejar nulos
    pesoItem: double.tryParse('${json['peso_item']}') ?? 0.0, 
    
    // 3. Verifica si el backend envía el objeto 'dimension' o los campos planos
    idDimension: (json['id_dimension'] as num?)?.toInt() ?? 
                 (json['dimension']?['id_dimension'] as num?)?.toInt() ?? 0,
                 
    nombreDimension: json['nombre_dimension']?.toString() ?? 
                     json['dimension']?['nombre_dimension']?.toString() ?? 'Sin Dimensión',
    
    labelVerdadero: json['label_verdadero']?.toString() ?? 'SÍ',
    labelFalso: json['label_falso']?.toString() ?? 'NO',
  );
}
}