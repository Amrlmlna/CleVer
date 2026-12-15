class PDFGenerationResult {
  final List<int> bytes;
  final String pdfUrl;
  final String? remotePath;
  final bool fromCache;
  final int? remainingFreeExports;

  PDFGenerationResult({
    required this.bytes,
    required this.pdfUrl,
    this.remotePath,
    this.fromCache = false,
    this.remainingFreeExports,
  });
}
