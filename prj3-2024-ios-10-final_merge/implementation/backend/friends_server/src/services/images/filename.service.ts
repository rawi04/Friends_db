import { injectable, BindingScope } from "@loopback/core";
import path from "path";

@injectable({scope: BindingScope.TRANSIENT})
export class FileNameService{
  private maxLength = 255;
  private allowedExtensions = ['.jpg', '.jpeg', '.png'];

  replaceSpecialCharacters(filename: string) : string{
    return filename.replace(/[^a-zA-Z0-9.-_]/g, '_');  //replace special characters with underscores
  }

  truncateName(filename: string) : string{
    if(filename.length > this.maxLength){
      return filename.substring(0, this.maxLength);
    }
    else return filename;
  }

  toLowercase(filename: string) : string{
    return filename.toLowerCase();
  }

  normalizeUnicode(filename: string) : string {
    return filename.normalize('NFC');
  }

  isValidExtension(filename: string) : boolean {
    const ext = path.extname(filename).toLowerCase();
    return this.allowedExtensions.includes(ext);
  }



  public sanitizeFilename(filename : string) : string{
    let safeName = this.toLowercase(filename);                    
    safeName = this.truncateName(filename);
    safeName = this.replaceSpecialCharacters(filename);
    safeName = this.normalizeUnicode(filename);

    if (!this.isValidExtension(filename)) {
      throw new Error('Invalid file type');
    }
    return safeName;
  } 
}