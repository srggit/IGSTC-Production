@IsTest
public class ReviewerReportTest {

    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{}');
            res.setStatusCode(200);
            return res;
        }
    }

    @IsTest
    static void testReviewerReportMethods() {

        // ===== Test Data Setup =====
        Campaign camp = new Campaign(Name = 'Test Campaign');
        insert camp;

        YealyCall__c yearly = new YealyCall__c(Year__c = '2025');
        insert yearly;

        Question_Template__c qTemp = new Question_Template__c(
            Name = 'QTemp',
            Yearly_Call__c = yearly.Id
        );
        insert qTemp;
        
      RecordType rt = [SELECT Id FROM RecordType WHERE SObjectType = 'Application_Proposal__c' AND DeveloperName = 'Two_Plus_Two' LIMIT 1];
		Id recordTypeId = rt.Id;
        // Proposal 1 (Selected)
        Application_Proposal__c proposal1 = new Application_Proposal__c(
            Campaign__c = camp.Id,
            Question_Template__c = qTemp.Id,
            Stage__c = '1st Stage',
            Proposal_Stages__c = 'Submitted',
             RecordTypeId = recordTypeId,
            Generate_Reviewer_Document__c = true
        );

        // Proposal 2 (Not Selected)
        Application_Proposal__c proposal2 = new Application_Proposal__c(
            Campaign__c = camp.Id,
            Question_Template__c = qTemp.Id,
            Stage__c = '2nd Stage',
            Proposal_Stages__c = 'Submitted',
             RecordTypeId = recordTypeId,
            Generate_Reviewer_Document__c = false
        );

        insert new List<Application_Proposal__c>{proposal1, proposal2};

        Reviewer__c reviewer = new Reviewer__c(
            Name = 'Test Reviewer',
            Email__c = 'test@example.com'
        );
        insert reviewer;

        Reviewer_Mapping__c mapping1 = new Reviewer_Mapping__c(
            Reviewer__c = reviewer.Id,
            Proposals__c = proposal1.Id,
            Stage__c = 'Submitted',
            Proposal_Stage__c = '1st Stage',
            Generate_Reviewer_Document__c = false
        );

        Reviewer_Mapping__c mapping2 = new Reviewer_Mapping__c(
            Reviewer__c = reviewer.Id,
            Proposals__c = proposal2.Id,
            Stage__c = 'Submitted',
            Proposal_Stage__c = '1st Stage',
            Generate_Reviewer_Document__c = true
        );

        insert new List<Reviewer_Mapping__c>{mapping1, mapping2};

        APXTConga4__Conga_Solution__c sol =
            new APXTConga4__Conga_Solution__c(Name = 'Test Solution');
        insert sol;

        // Prevent callout errors
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // ===== Execute Methods =====
        Test.startTest();

        // 1. Aggregate
        List<ReviewerReport.ReviewerMappingCount> counts =
            ReviewerReport.getReviewerMappingCounts();

        // 2. Reviewer details
        List<Reviewer_Mapping__c> details =
            ReviewerReport.getReviewerDetails('Test Reviewer');

        // 3. Campaigns
        List<Campaign> campaigns =
            ReviewerReport.getCampaignName();

        // 4. Years
        List<YealyCall__c> years =
            ReviewerReport.getYear();

        // 5. Proposals WITHOUT stage filter
        List<Application_Proposal__c> proposalsNoStage =
            ReviewerReport.getProposals(camp.Id, '2025', '');

        // 6. Proposals WITH stage filter
        List<Application_Proposal__c> proposalsWithStage =
            ReviewerReport.getProposals(camp.Id, '2025', 'Submitted');

        // 7. Invalid year (edge case)
        List<Application_Proposal__c> proposalsInvalidYear =
            ReviewerReport.getProposals(camp.Id, 'invalid', '');

        // 8. Stage picklist
        List<String> stages =
            ReviewerReport.getStageOptions();

        // 9. Conga solution
        APXTConga4__Conga_Solution__c solution =
            ReviewerReport.getCongaSolution('Test Solution');

        // 10. Update reviewer doc flag
        ReviewerReport.updateGenerateReviewerDoc(
            new List<Application_Proposal__c>{proposal1},
            'Submitted'
        );

        Test.stopTest();

       
    }
}