
public class MultiSelectScenarioTriggerHandler {

   private static final Map<Integer, String> STATUS_RULES = new Map<Integer, String>{
        // key => Account multi-select value (semicolon separated)
        0 => null,
        1 => 'In-Progress',              // only Active
        2 => 'Completed',                // only In-Progress
        4 => 'Completed',                // only Completed (adjust if needed)
        3 => 'Completed',                // Active + In-Progress
        5 => 'In-Progress',              // Active + Completed
        6 => 'Active',                   // In-Progress + Completed
        7 => 'In-Progress;Active'        // Active + In-Progress + Completed
    };
   public static void calculateAndUpdateAccStatus(Map<Id,Contact> oldConMap , List<Contact> newConList,List<Contact> oldConList){
		/*Map<Integer,String> binaryValueMap = new Map<Integer,String>{
			0 => null,
			1 => 'In-Progress', //
		}*/
		Set<Id> accIds = new Set<Id>();
		Map<Id, Map<String, Integer>> countsByAcc = new Map<Id, Map<String, Integer>>();
		if(oldConList!=null && newConList == null){
			for(Contact con : oldConList){
				accIds.add(con.AccountId);
			}
		}
		else if(newConList != null){
			for(Contact con : newConList){
				if(oldConMap == null && con.AccountId != null && con.Status__c != null){
					accIds.add(con.AccountId);
				}
				else if(oldConMap!=null && oldConMap.get(con.Id).Status__c != con.Status__c ){
					accIds.add(con.AccountId);
				}
		}
		for (AggregateResult ar : [
            SELECT AccountId accId, Status__c st, COUNT(Id) cnt
            FROM Contact
            WHERE AccountId IN :accIds
            GROUP BY AccountId, Status__c
        ]) {
            Id accId = (Id) ar.get('accId');
            String st = (String) ar.get('st');
            Integer cnt = (Integer) ar.get('cnt');

            if (!countsByAcc.containsKey(accId)) countsByAcc.put(accId, new Map<String, Integer>());
            countsByAcc.get(accId).put(st, cnt);
        }

        List<Account> updates = new List<Account>();

        for (Id accId : accIds) {
            Map<String, Integer> m = countsByAcc.get(accId);

            Integer activeCnt    = (m == null || !m.containsKey('Active'))      ? 0 : m.get('Active');
            Integer inProgCnt    = (m == null || !m.containsKey('In-Progress')) ? 0 : m.get('In-Progress');
            Integer completedCnt = (m == null || !m.containsKey('Completed'))   ? 0 : m.get('Completed');

            String statusMulti = computeAccountStatus(activeCnt, inProgCnt, completedCnt);

            Account a = new Account(
                Id = accId,
                Total_Active__c = activeCnt,
                Total_InProgress__c = inProgCnt,
                Total_Completed__c = completedCnt,
                Status__c = statusMulti // multi-select string with ;
            );
            updates.add(a);
        }

        if (!updates.isEmpty()) update updates;
    }
}
    private static String computeAccountStatus(Integer a, Integer i, Integer c) {
        Integer key = 0;
        if (a != null && a > 0) key += 1;
        if (i != null && i > 0) key += 2;
        if (c != null && c > 0) key += 4;
        return STATUS_RULES.get(key);
    }
}
