public with sharing class N8nHttpClient {

    private static final String CONFIG_NAME = 'AuthRequest';
    private static final Integer DEFAULT_TIMEOUT = 120000; // 120 seconds
    private static final Integer SUCCESS_CODE = 200;


    @AuraEnabled
    public static String sendRequest(String prompt) {
        try {
            N8nCredential__mdt config = getConfiguration();
            HttpRequest request = buildHttpRequest(config, prompt);
            HttpResponse response = executeRequest(request);
            return handleResponse(response);
        } catch (Exception e) {
            logError('sendRequest failed', e);
            throw new AuraHandledException('Failed to send request: ' + e.getMessage());
        }
    }

    private static N8nCredential__mdt getConfiguration() {
        N8nCredential__mdt config = N8nCredential__mdt.getInstance(CONFIG_NAME);

        if (config == null) {
            String errorMsg = 'N8N Credentials not found. Please configure the Custom Metadata: ' + CONFIG_NAME;
            System.debug(LoggingLevel.ERROR, errorMsg);
            throw new AuraHandledException(errorMsg);
        }

        System.debug(LoggingLevel.INFO, 'N8N configuration loaded successfully');
        return config;
    }

    private static HttpRequest buildHttpRequest(N8nCredential__mdt config, String prompt) {
        HttpRequest request = new HttpRequest();

        String endpoint = config.Url__c + config.Path__c;
        request.setEndpoint(endpoint);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');

        String requestBody = buildRequestBody(prompt);
        request.setBody(requestBody);

        Integer timeout = config.Timeout__c != null ? Integer.valueOf(config.Timeout__c) : DEFAULT_TIMEOUT;
        request.setTimeout(timeout);

        System.debug(LoggingLevel.DEBUG, 'HTTP Request built - Endpoint: ' + endpoint + ', Timeout: ' + timeout + 'ms');
        return request;
    }

    private static String buildRequestBody(String prompt) {
        Map<String, String> requestBodyMap = new Map<String, String>{
            'agentAnswer' => prompt
        };
        return JSON.serialize(requestBodyMap);
    }

    private static HttpResponse executeRequest(HttpRequest request) {
        Http h = new Http();
        HttpResponse response = h.send(request);

        System.debug(LoggingLevel.INFO, 'HTTP Response received - Status Code: ' + response.getStatusCode());
        System.debug(LoggingLevel.DEBUG, 'Response Body: ' + response.getBody());

        return response;
    }

    private static String handleResponse(HttpResponse response) {
        if (response.getStatusCode() == SUCCESS_CODE) {
            System.debug(LoggingLevel.INFO, 'Request processed successfully');
            return response.getBody();
        } else {
            String errorMsg = 'HTTP Error: ' + response.getStatusCode() + ' - ' + response.getStatus();
            System.debug(LoggingLevel.ERROR, errorMsg);
            throw new AuraHandledException(errorMsg);
        }
    }

    private static void logError(String context, Exception e) {
        System.debug(LoggingLevel.ERROR, context + ' - Exception Type: ' + e.getTypeName());
        System.debug(LoggingLevel.ERROR, 'Error Message: ' + e.getMessage());
        System.debug(LoggingLevel.ERROR, 'Stack Trace: ' + e.getStackTraceString());
    }
}