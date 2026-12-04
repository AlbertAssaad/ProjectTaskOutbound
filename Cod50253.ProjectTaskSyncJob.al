codeunit 50253 "Project Task Sync Job"
{
    trigger OnRun()
    var
        ProjectTask: Record "Project Task";
        ProjectTaskOutbound: Codeunit "Project Task Outbound";
    begin
        ProjectTask.SetFilter("External Todo Id", '<>%1', 0);
        if ProjectTask.FindSet() then
            repeat
                ProjectTaskOutbound.FetchTodo(ProjectTask, ProjectTask."External Todo Id");
            until ProjectTask.Next() = 0;
    end;
}