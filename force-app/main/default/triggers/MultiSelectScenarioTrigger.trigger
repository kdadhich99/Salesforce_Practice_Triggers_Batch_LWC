trigger MultiSelectScenarioTrigger on Contact (after insert, after delete, after update, after undelete){
		MultiSelectScenarioTriggerHandler.calculateAndUpdateAccStatus(trigger.oldMap, trigger.new,trigger.old);
}