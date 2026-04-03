// Code

/*[
  { "Name": "Alice", "City": "New York" },
  { "Name": "Bob", "City": "San Francisco" },
  { "Name": "Charlie", "City": "New York" }
]

{
  "New York": [ { "Name": "Alice" }, { "Name": "Charlie" } ],
  "San Francisco": [ { "Name": "Bob" } ]
}*/

public class JSONManipulator {
    public static String convertJSON(String jsonString){
        List<Object> jsonList = (List<Object>)JSON.deserializeUntyped(jsonString);
        Map<String,List<Map<String,Object>>> mapCityNames = new Map<String,List<Map<String,Object>>>();
        for(Object obj : jsonList){
            Map<String,Object> objMap = (Map<String,Object>)obj;
            String city = (String)objMap.get('City');
            String name = (String)objMap.get('Name');
            if(!mapCityNames.containsKey(city)){
                mapCityNames.put(city, new List<Map<String,Object>>());
            }

            mapCityNames.get(city).add(new Map<String,Object>{'Name' => name});
        }
        return JSON.serialize(mapCityNames);
    }
}