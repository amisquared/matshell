pragma Singleton

import QtQuick
import Quickshell.Services.Pipewire

QtObject {
    id: root

    // Links only report a real PwLink.state once the registry is bound to
    // both their endpoints and the links themselves, so track everything.
    readonly property PwObjectTracker tracker: PwObjectTracker {
        objects: Pipewire.nodes.values.concat(Pipewire.links.values)
    }

    // A capture stream is a Stream/Input/Audio node fed by a real source.
    // Output streams such as players never appear as a link source here.
    readonly property bool micActive: {
        const links = Pipewire.links.values;
        for (let i = 0; i < links.length; i++) {
            const link = links[i];
            if (link.state !== PwLinkState.Active || !link.source || !link.target)
                continue;

            const type = link.source.type;
            if ((type & PwNodeType.Audio) && (type & PwNodeType.Source)
                    && !(type & PwNodeType.Stream)
                    && link.target.type === PwNodeType.AudioInStream)
                return true;
        }
        return false;
    }

    // Quickshell maps Stream/Input/Video to type 0, so the target cannot be
    // used to tell camera streams from anything else. Instead require the
    // xdg-desktop-portal camera role, falling back to known V4L2/libcamera
    // node names when properties are not available. This also keeps screen
    // sharing from showing up as a camera.
    readonly property bool cameraActive: {
        const links = Pipewire.links.values;
        for (let i = 0; i < links.length; i++) {
            const link = links[i];
            if (link.state === PwLinkState.Active && root.isCameraNode(link.source))
                return true;
        }
        return false;
    }

    function isCameraNode(node) {
        if (!node)
            return false;

        const type = node.type;
        if (!(type & PwNodeType.Video) || !(type & PwNodeType.Source)
                || (type & PwNodeType.Stream))
            return false;

        const properties = node.properties;
        const role = properties ? properties["media.role"] : undefined;
        if (role !== undefined)
            return role === "Camera";

        return node.name.startsWith("v4l2_input.")
            || node.name.startsWith("libcamera_input.");
    }
}
