class AnalysisRecord {
  
  final int? id;
  
  final String imagePath;
  
  final String analysisResult;
  
  final DateTime analysisDate;

  AnalysisRecord({
    this.id,
    required this.imagePath,
    required this.analysisResult,
    required this.analysisDate,
    });

    Map<String,dynamic> toMap(){
      return{
        'id':id,
        'image_path':imagePath,
        'analysis_result': analysisResult,
        'analysis_date':analysisDate.toIso8601String(),
      };
    }
    factory AnalysisRecord.fromMap(Map<String,dynamic> map){
      return AnalysisRecord(
         id:map['id'],
         imagePath: map['image_path'],
         analysisResult:map['analysis_result'],
         analysisDate: DateTime.parse(map['analysis_date']),
         );
    }
}