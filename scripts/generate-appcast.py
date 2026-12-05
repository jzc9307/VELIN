#!/usr/bin/env python3
"""VELIN P-256 appcast wrapper; not a Sparkle Ed25519 feed."""
import base64,json,pathlib,sys,xml.etree.ElementTree as ET
folder=pathlib.Path(sys.argv[1]);envelope=(folder/'VELIN-update.json').read_bytes();payload=json.loads(base64.b64decode(json.loads(envelope)['payload']))
ET.register_namespace('velin','https://velin.app/updates/v1');rss=ET.Element('rss',version='2.0');channel=ET.SubElement(rss,'channel');ET.SubElement(channel,'title').text='VELIN for Mac';item=ET.SubElement(channel,'item');ET.SubElement(item,'title').text='VELIN '+payload['version'];ET.SubElement(item,'description').text=payload['notes'];ET.SubElement(item,'enclosure',url=payload['mac']['url'],length=str(payload['mac']['size']),type='application/zip');ET.SubElement(item,'{https://velin.app/updates/v1}signedManifest').text=base64.b64encode(envelope).decode();ET.indent(rss);ET.ElementTree(rss).write(folder/'VELIN-macOS-arm64-appcast.xml',encoding='utf-8',xml_declaration=True)
