/**
 * Created on 2024/12/12
 */
package apng

public class APngManager {
    public init() {

    }

    func getResource(resource: Resource, context: AbilityContext): Array<UInt8> {
    let resourceManager = getContext().resourceManager
    if (context) {
      resourceManager = context.resourceManager
    } else if (getMainContext()) {
      resourceManager = getMainContext().resourceManager
    }
    return await resourceManager.getMediaContent(resource.id);
  }

}