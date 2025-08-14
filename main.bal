import ballerina/http;
import ballerina/io;

// Initialize HTTP client at module level
http:Client httpClient = check new ("https://jsonplaceholder.typicode.com", 
    config = {timeout: <decimal>timeoutSeconds});

public function main() returns error? {
    io:println("Starting API integration with 3 endpoints...");
    
    // Call API 1
    ProcessingResult result1 = check callApiAndProcess(apiName = "API-1", url = api1Url);
    io:println(string `${result1.apiName}: Status ${result1.statusCode} - ${result1.path} - ${result1.result}`);
    
    // Call API 2
    ProcessingResult result2 = check callApiAndProcess(apiName = "API-2", url = api2Url);
    io:println(string `${result2.apiName}: Status ${result2.statusCode} - ${result2.path} - ${result2.result}`);
    
    // Call API 3
    ProcessingResult result3 = check callApiAndProcess(apiName = "API-3", url = api3Url);
    io:println(string `${result3.apiName}: Status ${result3.statusCode} - ${result3.path} - ${result3.result}`);
    
    io:println("Integration completed successfully!");
}

// Function to call API and process based on status code
function callApiAndProcess(string apiName, string url) returns ProcessingResult|error {
    io:println(string `Calling ${apiName} at ${url}...`);
    
    // Make HTTP GET request
    http:Response|error response = httpClient->get(path = url);
    
    if response is error {
        // Network error path
        return {
            apiName: apiName,
            statusCode: 0,
            path: "ERROR_PATH",
            result: string `Network error: ${response.message()}`
        };
    }
    
    // Extract status code from response
    int statusCode = response.statusCode;
    
    // Route based on status code
    if statusCode == 200 {
        // Success path
        return check handleSuccessPath(apiName = apiName, statusCode = statusCode, response = response);
    } else if statusCode >= 500 {
        // Server error path
        return check handleServerErrorPath(apiName = apiName, statusCode = statusCode, response = response);
    } else if statusCode >= 400 {
        // Client error path
        return check handleClientErrorPath(apiName = apiName, statusCode = statusCode, response = response);
    } else {
        // Other status codes path
        return check handleOtherStatusPath(apiName = apiName, statusCode = statusCode, response = response);
    }
}

// Handle successful responses (200)
function handleSuccessPath(string apiName, int statusCode, http:Response response) returns ProcessingResult|error {
    json payload = check response.getJsonPayload();
    
    return {
        apiName: apiName,
        statusCode: statusCode,
        path: "SUCCESS_PATH",
        result: "Data processed successfully"
    };
}

// Handle server errors (500+)
function handleServerErrorPath(string apiName, int statusCode, http:Response response) returns ProcessingResult|error {
    string|error payload = response.getTextPayload();
    string errorMessage = payload is error ? "Unable to read error message" : payload;
    
    return {
        apiName: apiName,
        statusCode: statusCode,
        path: "SERVER_ERROR_PATH",
        result: string `Server error encountered: ${errorMessage}`
    };
}

// Handle client errors (400-499)
function handleClientErrorPath(string apiName, int statusCode, http:Response response) returns ProcessingResult|error {
    string|error payload = response.getTextPayload();
    string errorMessage = payload is error ? "Unable to read error message" : payload;
    
    return {
        apiName: apiName,
        statusCode: statusCode,
        path: "CLIENT_ERROR_PATH",
        result: string `Client error: ${errorMessage}`
    };
}

// Handle other status codes
function handleOtherStatusPath(string apiName, int statusCode, http:Response response) returns ProcessingResult|error {
    return {
        apiName: apiName,
        statusCode: statusCode,
        path: "OTHER_STATUS_PATH",
        result: string `Unexpected status code: ${statusCode}`
    };
}