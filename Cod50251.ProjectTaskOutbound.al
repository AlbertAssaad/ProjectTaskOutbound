codeunit 50251 "Project Task Outbound"
{
    var
        ServiceBaseUrlTok: Label 'https://jsonplaceholder.typicode.com', Locked = true;
        NoAnswerErr: Label 'The service at %1 did not respond. Check the connection and try again.';
        ServiceRefusedErr: Label 'The service returned an error: %1 %2.';
        BlockedErr: Label 'Outbound calls are blocked for this extension. Open Extension Management, click this extension, and turn on Allow HttpClient Requests.';
        NotJsonErr: Label 'The service response is not valid JSON.';
    // FetchTodo and PushCompletion go here.
    procedure FetchTodo(var ProjectTask: Record "Project Task"; TodoId: Integer)
    var
        ProjectTaskMgt: Codeunit "Project Task Mgt.";
        Client: HttpClient;
        Response: HttpResponseMessage;
        Payload: JsonObject;
        TitleToken: JsonToken;
        CompletedToken: JsonToken;
        ResponseText: Text;
        RequestUrl: Text;
        CallSent: Boolean;
    begin
        RequestUrl := StrSubstNo('%1/todos/%2', ServiceBaseUrlTok, TodoId);
        Client.Timeout := 10000;
        CallSent := Client.Get(RequestUrl, Response);
        if not CallSent then
            Error(NoAnswerErr, RequestUrl);
        if not Response.IsSuccessStatusCode() then begin
            if Response.IsBlockedByEnvironment() then
                Error(BlockedErr);
            Error(ServiceRefusedErr, Response.HttpStatusCode(), Response.ReasonPhrase());
        end;
        Response.Content().ReadAs(ResponseText);
        if not Payload.ReadFrom(ResponseText) then
            Error(NotJsonErr);
        if Payload.Get('title', TitleToken) then
            ProjectTask."External Title" :=
                CopyStr(TitleToken.AsValue().AsText(), 1, MaxStrLen(ProjectTask."External Title"));
        ProjectTask."External Todo Id" := TodoId;
        ProjectTask."Last Sync At" := CurrentDateTime();
        ProjectTask."Last Sync Status" := 'Fetched';
        ProjectTask.Modify(true);
        if Payload.Get('completed', CompletedToken) then
            if CompletedToken.AsValue().AsBoolean() then
                ProjectTaskMgt.CompleteTask(ProjectTask);
    end;

    procedure PushCompletion(var ProjectTask: Record "Project Task")
    var
        Client: HttpClient;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        Response: HttpResponseMessage;
        Body: JsonObject;
        Echo: JsonObject;
        RefToken: JsonToken;
        BodyText: Text;
        ResponseText: Text;
        CallSent: Boolean;
    begin
        Body.Add('title', ProjectTask."No.");
        Body.Add('body', StrSubstNo('Completed in Business Central on %1', CurrentDateTime()));
        Body.Add('userId', 1);
        Body.WriteTo(BodyText);
        Content.WriteFrom(BodyText);
        Content.GetHeaders(ContentHeaders);
        if ContentHeaders.Contains('Content-Type') then
            ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/json');
        Client.Timeout := 10000;
        CallSent := Client.Post(StrSubstNo('%1/posts', ServiceBaseUrlTok), Content, Response);
        if not CallSent then
            Error(NoAnswerErr, ServiceBaseUrlTok);
        if not Response.IsSuccessStatusCode() then
            Error(ServiceRefusedErr, Response.HttpStatusCode(), Response.ReasonPhrase());
        Response.Content().ReadAs(ResponseText);
        if Echo.ReadFrom(ResponseText) then
            if Echo.Get('id', RefToken) then
                ProjectTask."Outbound Ref No." := RefToken.AsValue().AsInteger();
        ProjectTask."Last Sync Status" := 'Sent';
        ProjectTask."Last Sync At" := CurrentDateTime();
        ProjectTask.Modify(true);
    end;
}