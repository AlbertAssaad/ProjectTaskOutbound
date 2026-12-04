pageextension 50252 "Project Task Card Outbound" extends "Project Task Card"
{
    layout
    {
        addlast(Content)
        {
            group(ExternalSync)
            {
                Caption = 'External Sync';
                field("External Todo Id"; Rec."External Todo Id")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the id of the matching todo in the external service.';
                }
                field("External Title"; Rec."External Title")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the title returned by the external service.';
                }
                field("Last Sync At"; Rec."Last Sync At")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the task was last synced.';
                }
                field("Last Sync Status"; Rec."Last Sync Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the result of the last sync.';
                }
                field("Outbound Ref No."; Rec."Outbound Ref No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the reference number returned by the external service.';
                }
            }
        }
    }
    actions
    {
        addlast(Processing)
        {
            action(FetchFromService)
            {
                Caption = 'Fetch from Service';
                ApplicationArea = All;
                Image = Refresh;
                ToolTip = 'Reads the matching todo from the external service.';
                trigger OnAction()
                var
                    ProjectTaskOutbound: Codeunit "Project Task Outbound";
                begin
                    Rec.TestField("External Todo Id");
                    ProjectTaskOutbound.FetchTodo(Rec, Rec."External Todo Id");
                    CurrPage.Update(false);
                end;
            }
            action(SendCompletion)
            {
                Caption = 'Send Completion';
                ApplicationArea = All;
                Image = SendTo;
                ToolTip = 'Sends a completion notice to the external service.';
                trigger OnAction()
                var
                    ProjectTaskOutbound: Codeunit "Project Task Outbound";
                begin
                    ProjectTaskOutbound.PushCompletion(Rec);
                    CurrPage.Update(false);
                end;
            }
        }
    }
}