// API response structure
public type ApiResponse record {
    int statusCode;
    string message;
    anydata data?;
};

// Processing result for each API call
public type ProcessingResult record {
    string apiName;
    int statusCode;
    string path;
    string result;
};